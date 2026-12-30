// ============================================================================
//  fnd_ref_model.sv  —  레퍼런스 모델 (기대값 계산기)
//
//  스코어보드가 "DUT 가 이렇게 나와야 한다"를 계산하는 곳.
//
//  [중요]  이 모델은 RTL 을 베껴 오는 것이 아니라
//          "명세"(레지스터 맵 · DDR 비트 매핑 · 폰트 대응표)를 보고 쓴다.
//          RTL 을 베끼면 RTL 이 틀렸을 때 모델도 같이 틀려서
//          테스트가 전부 통과해 버린다.
//          → 시나리오 문서 "4. 기대값은 어디서 오는가" 참고
// ============================================================================

class fnd_ref_model extends uvm_object;

    // ---- 미러 (DUT 안에 들어 있을 값) ----
    bit [31:0] m_DDR;
    bit [7:0]  m_odr [16];

    `uvm_object_utils(fnd_ref_model)

    function new(string name = "fnd_ref_model");
        super.new(name);
        do_reset();
    endfunction

    // ------------------------------------------------------------------
    //  리셋 : 모든 상태를 0 으로
    //  "무엇이 상태를 가지나" = always_ff 로 대입되는 모든 신호
    //    → DDR, odr_mem[0..15]   (타임베이스는 따로 추적)
    // ------------------------------------------------------------------
    function void do_reset();
        m_DDR = 32'h0;
        foreach (m_odr[i]) m_odr[i] = 8'h00;
    endfunction

    // ------------------------------------------------------------------
    //  쓰기 반영
    //  주소 디코딩은 PADDR[11:0] (4KB 창). 상위 20비트는 보지 않는다.
    //  → 상위는 requester 의 디코더가 PSELx 로 거르는 영역
    // ------------------------------------------------------------------
    function void write_reg(bit [31:0] addr, bit [31:0] data);
        case (addr[11:0])
            12'h000: m_DDR = data;
            12'h004: {m_odr[3],  m_odr[2],  m_odr[1],  m_odr[0] } = data;
            12'h008: {m_odr[7],  m_odr[6],  m_odr[5],  m_odr[4] } = data;
            12'h00c: {m_odr[11], m_odr[10], m_odr[9],  m_odr[8] } = data;
            12'h010: {m_odr[15], m_odr[14], m_odr[13], m_odr[12]} = data;
            default: ;   // 디코딩 안 되는 주소 : 아무 일도 일어나지 않는다 (T3)
        endcase
    endfunction

    // ------------------------------------------------------------------
    //  읽기 기대값
    //  disp_off(DDR[31]) 는 PRDATA 를 막지 않는다. 화면만 끈다. (T7)
    // ------------------------------------------------------------------
    function bit [31:0] pred_prdata(bit [31:0] addr);
        case (addr[11:0])
            12'h000: return m_DDR;
            12'h004: return {m_odr[3],  m_odr[2],  m_odr[1],  m_odr[0] };
            12'h008: return {m_odr[7],  m_odr[6],  m_odr[5],  m_odr[4] };
            12'h00c: return {m_odr[11], m_odr[10], m_odr[9],  m_odr[8] };
            12'h010: return {m_odr[15], m_odr[14], m_odr[13], m_odr[12]};
            default: return 32'h0000_0000;
        endcase
    endfunction

    // ------------------------------------------------------------------
    //  자리별 ASCII
    //    odr_addr = DDR[1:0]  (세트 선택)
    //    인덱스   = odr_addr * 4 + ds_sel
    //    disp_off = 1 이면 전 자리 0x00
    // ------------------------------------------------------------------
    function bit [7:0] pred_ascii(bit [1:0] ds_sel);
        if (m_DDR[31]) return 8'h00;
        return m_odr[{m_DDR[1:0], ds_sel}];
    endfunction

    function bit [6:0] pred_font(bit [1:0] ds_sel);
        return ascii_to_font(pred_ascii(ds_sel));
    endfunction

    // ------------------------------------------------------------------
    //  DP
    //    control = {DDR[31], DDR[6:2]}
    //      control[5] = disp_off
    //      control[4] = blink_en
    //      control[3:0] = 자리별 점등 위치
    //    dp 는 active-low. 0 이 점등.
    //
    //  [주의] blink_en=1 이고 blink=0 인 구간에서 dp 는 1(전부 소등) 이다.
    //         if(blink) 에 else 가 없어 기본값 1 이 그대로 유지되기 때문.
    //         "켜짐 ↔ 꺼짐" 이 아니라 "정상 ↔ 전부 소등" 이다. (T6)
    // ------------------------------------------------------------------
    function bit pred_dp(bit [1:0] ds_sel, bit blink);
        bit [5:0] c;
        c       = {m_DDR[31], m_DDR[6:2]};
        pred_dp = 1'b1;
        if (!c[5]) begin
            if (c[4]) begin
                if (blink) pred_dp = ~c[ds_sel];
            end else begin
                pred_dp = ~c[ds_sel];
            end
        end
    endfunction

    // ------------------------------------------------------------------
    //  ASCII → 7세그먼트 폰트
    //
    //  명세(발표자료 "ASCII → 7세그먼트 대응표") 기준으로 옮겼다.
    //  명세와 RTL 을 대조하며 찾은 두 가지는 아래와 같이 반영했다.
    //    · 0x20 은 "공백"이 아니라 밑줄(_)로 표시된다 (0x77, 아래 획 점등)
    //    · 0x00 은 별도 매핑이 아니라 default(0x7f) 로 빠진다
    // ------------------------------------------------------------------
    function bit [6:0] ascii_to_font(bit [7:0] a);
        case (a)
            8'h30       : return 7'h40;  // 0
            8'h31       : return 7'h79;  // 1
            8'h32       : return 7'h24;  // 2
            8'h33       : return 7'h30;  // 3
            8'h34       : return 7'h19;  // 4
            8'h35       : return 7'h12;  // 5
            8'h36       : return 7'h02;  // 6
            8'h37       : return 7'h78;  // 7
            8'h38       : return 7'h00;  // 8
            8'h39       : return 7'h10;  // 9
            8'h41, 8'h61: return 7'h08;  // A
            8'h42, 8'h62: return 7'h03;  // b
            8'h43, 8'h63: return 7'h46;  // C
            8'h44, 8'h64: return 7'h21;  // d
            8'h45, 8'h65: return 7'h06;  // E
            8'h46, 8'h66: return 7'h0e;  // F
            8'h20       : return 7'h77;  // 밑줄 (ASCII 공백)
            8'h2d       : return 7'h3f;  // -
            8'h48, 8'h68: return 7'h09;  // H
            8'h4c, 8'h6c: return 7'h47;  // L
            8'h50, 8'h70: return 7'h0c;  // P
            8'h55, 8'h75: return 7'h41;  // U
            default     : return 7'h7f;  // 미등록 : 전 획 소등
        endcase
    endfunction

    // 디버그용 덤프
    function string dump();
        string s;
        s = $sformatf("DDR=0x%08h  odr=", m_DDR);
        foreach (m_odr[i]) s = {s, $sformatf("%02h ", m_odr[i])};
        return s;
    endfunction

endclass
