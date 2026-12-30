// ============================================================================
//  fnd_seq_lib.sv  —  시퀀스 모음
//
//  시나리오 문서(FND_검증시나리오.md)의 번호를 그대로 달았다.
//
//  [검사는 어디서 하나]
//    시퀀스는 자극만 만든다. 비교는 전부 스코어보드가 한다.
//    읽기를 한 번 하면 스코어보드가 미러와 비교하므로,
//    "전체 스냅샷 비교"는 5개 주소를 읽기만 하면 된다. → read_all()
// ============================================================================

// ----------------------------------------------------------------------------
//  베이스 시퀀스 : 공용 헬퍼
// ----------------------------------------------------------------------------
class fnd_base_seq extends uvm_sequence #(apb_item);

    `uvm_object_utils(fnd_base_seq)

    virtual fnd_if vif;
    int unsigned   DIV   = 10;
    int unsigned   SCANS = 4;

    // 레지스터 주소 (BASE 는 유닛 레벨에서 아무 값이나 가능. PSEL 은 드라이버가 든다)
    localparam bit [31:0] BASE  = 32'h2000_3000;
    localparam bit [11:0] A_DDR = 12'h000;
    localparam bit [11:0] A_B0  = 12'h004;
    localparam bit [11:0] A_B1  = 12'h008;
    localparam bit [11:0] A_B2  = 12'h00c;
    localparam bit [11:0] A_B3  = 12'h010;

    function new(string name = "fnd_base_seq");
        super.new(name);
    endfunction

    task pre_start();
        if (!uvm_config_db#(virtual fnd_if)::get(null, get_full_name(), "vif", vif))
            if (!uvm_config_db#(virtual fnd_if)::get(null, "uvm_test_top", "vif", vif))
                `uvm_fatal("NOVIF", "sequence: no virtual interface")
        void'(uvm_config_db#(int unsigned)::get(null, "uvm_test_top", "DIV",   DIV));
        void'(uvm_config_db#(int unsigned)::get(null, "uvm_test_top", "SCANS", SCANS));
    endtask

    // ---- 쓰기 ----
    task wr(bit [31:0] addr, bit [31:0] data, apb_kind_e k = APB_NORMAL);
        apb_item it = apb_item::type_id::create("wr");
        start_item(it);
        it.addr  = addr;  it.data = data;  it.write = 1'b1;  it.kind = k;
        finish_item(it);
    endtask

    // ---- 읽기 (비교는 스코어보드가 한다) ----
    task rd(bit [31:0] addr, apb_kind_e k = APB_NORMAL);
        apb_item it = apb_item::type_id::create("rd");
        start_item(it);
        it.addr  = addr;  it.write = 1'b0;  it.kind = k;
        finish_item(it);
    endtask

    // ---- 다섯 레지스터 전부 읽기 = 전체 스냅샷 비교 ----
    task read_all();
        rd(BASE + A_DDR);
        rd(BASE + A_B0);
        rd(BASE + A_B1);
        rd(BASE + A_B2);
        rd(BASE + A_B3);
    endtask

    // ---- 네 뱅크를 서로 다른 패턴으로 채운다 ----
    //  01 02 03 ... 0F 10 : 틀렸을 때 어느 바이트가 어디로 갔는지 바로 읽힌다
    task fill_banks();
        wr(BASE + A_B0, 32'h0403_0201);
        wr(BASE + A_B1, 32'h0807_0605);
        wr(BASE + A_B2, 32'h0C0B_0A09);
        wr(BASE + A_B3, 32'h100F_0E0D);
    endtask

    // ---- 스캔 n 바퀴 기다리기 ----
    task wait_scans(int unsigned n = 1);
        repeat (n * SCANS * DIV + 2) @(posedge vif.PCLK);
    endtask

    // ---- 특정 자리(ds_sel)가 될 때까지 기다리기  (T4-4 용) ----
    task wait_ds(bit [1:0] target);
        bit [1:0] cur;
        forever begin
            @(posedge vif.PCLK);
            case (vif.fnd_com)
                4'b1110: cur = 2'd0;
                4'b1101: cur = 2'd1;
                4'b1011: cur = 2'd2;
                default: cur = 2'd3;
            endcase
            if (cur == target) break;
        end
    endtask

endclass


// ============================================================================
//  T0  리셋
// ============================================================================
class seq_t0_reset extends fnd_base_seq;
    `uvm_object_utils(seq_t0_reset)
    function new(string name = "seq_t0_reset"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T0-0 : after reset, all registers must be 0", UVM_LOW)
        read_all();
        wait_scans(2);              // 출력도 전 자리 0x7f / dp=1 이어야 한다
    endtask
endclass


class seq_t0_reset_during_write extends fnd_base_seq;
    `uvm_object_utils(seq_t0_reset_during_write)
    function new(string name = "seq_t0_reset_during_write"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T0-2 : write while in reset -> must NOT be stored", UVM_LOW)
        // 리셋을 내린 채로 쓰기를 때린다
        vif.PRESETn <= 1'b0;
        repeat (2) @(posedge vif.PCLK);
        wr(BASE + A_DDR, 32'hFFFF_FFFF);
        wr(BASE + A_B0,  32'hFFFF_FFFF);
        repeat (2) @(posedge vif.PCLK);
        vif.PRESETn <= 1'b1;
        repeat (2) @(posedge vif.PCLK);

        `uvm_info("SEQ", "T0-3 : first write right after reset release", UVM_LOW)
        wr(BASE + A_DDR, 32'h0000_0000);
        read_all();
    endtask
endclass


// ============================================================================
//  T0-1  클럭을 멈춘 채 리셋
//    겨냥 : 비동기 리셋이 동기로 잘못 짜임
//    비동기 리셋이라면 클럭이 죽어 있어도 레지스터가 0 이 되어야 한다.
// ============================================================================
class seq_t0_async_reset extends fnd_base_seq;
    `uvm_object_utils(seq_t0_async_reset)
    function new(string name = "seq_t0_async_reset"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T0-1 : fill with non-zero first", UVM_LOW)
        wr(BASE + A_DDR, 32'h0000_003C);
        fill_banks();
        read_all();

        `uvm_info("SEQ", "T0-1 : assert reset while clock is stopped", UVM_LOW)
        vif.reset_without_clock(100);

        `uvm_info("SEQ", "T0-1 : all must read 0", UVM_LOW)
        read_all();
    endtask
endclass


// ============================================================================
//  T1-0  기본 쓰기 · 읽기
// ============================================================================
class seq_t1_basic extends fnd_base_seq;
    `uvm_object_utils(seq_t1_basic)
    function new(string name = "seq_t1_basic"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T1-0 : basic wr/rd - byte order (little endian)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0000_0000);
        wr(BASE + A_B0,  32'h3332_3130);   // "0123"  (AN0='0')
        wr(BASE + A_B1,  32'h6463_6241);   // "Abcd"  (AN0='A')
        wr(BASE + A_B2,  32'h2020_2D2D);
        wr(BASE + A_B3,  32'h5550_4C48);   // "HLPU"
        read_all();
        wait_scans(2);
    endtask
endclass


// ============================================================================
//  T1-1  뱅크 간 침범  ★
//    겨냥 : odr_mem 인덱스 오타 (뱅크 2 를 [8] 이 아니라 [7] 부터 시작 등)
// ============================================================================
class seq_t1_bank_cross extends fnd_base_seq;
    `uvm_object_utils(seq_t1_bank_cross)
    function new(string name = "seq_t1_bank_cross"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T1-1 : bank cross (write side effect)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        fill_banks();
        read_all();                                   // 기준 스냅샷

        `uvm_info("SEQ", "  overwrite bank 1 only", UVM_LOW)
        wr(BASE + A_B1, 32'hFFFF_FFFF);
        read_all();                                   // 나머지 셋이 그대로여야 한다

        `uvm_info("SEQ", "  overwrite bank 3 only", UVM_LOW)
        wr(BASE + A_B3, 32'hAAAA_AAAA);
        read_all();

        `uvm_info("SEQ", "  overwrite bank 0 only", UVM_LOW)
        wr(BASE + A_B0, 32'h5555_5555);
        read_all();
    endtask
endclass


// ============================================================================
//  T1-2  바이트 레인 독립성
//    겨냥 : 비트 슬라이스 오류, 레인 내 비트 고착
// ============================================================================
class seq_t1_lane extends fnd_base_seq;
    `uvm_object_utils(seq_t1_lane)
    function new(string name = "seq_t1_lane"); super.new(name); endfunction

    task body();
        bit [31:0] lane [4];
        lane = '{32'h0000_00FF, 32'h0000_FF00, 32'h00FF_0000, 32'hFF00_0000};
        `uvm_info("SEQ", "T1-2 : byte lane independence", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        foreach (lane[i]) begin
            wr(BASE + A_B0, lane[i]);
            rd(BASE + A_B0);
            rd(BASE + A_B1);        // 옆 뱅크가 안 건드려졌는지도 같이
        end
    endtask
endclass


// ============================================================================
//  T1-3  walking ones / zeros
//    겨냥 : 소스 중복(bridging), 역순 연결, 폭 잘림, stuck-at
//
//    한 번에 한 비트만 1 이어야 "어느 비트가 어디로 샜는지" 드러난다.
//    0xFFFF_FFFF 한 번으로는 소스 중복을 절대 못 잡는다.
// ============================================================================
class seq_t1_walking extends fnd_base_seq;
    `uvm_object_utils(seq_t1_walking)
    function new(string name = "seq_t1_walking"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T1-3 : walking ones (DDR 32bit)", UVM_LOW)
        for (int i = 0; i < 32; i++) begin
            wr(BASE + A_DDR, 32'h1 << i);
            rd(BASE + A_DDR);
        end

        `uvm_info("SEQ", "T1-3 : walking zeros (catch stuck-at-1)", UVM_LOW)
        for (int i = 0; i < 32; i++) begin
            wr(BASE + A_DDR, ~(32'h1 << i));
            rd(BASE + A_DDR);
        end

        `uvm_info("SEQ", "T1-3 : walking ones (ODR bank 0)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        for (int i = 0; i < 32; i++) begin
            wr(BASE + A_B0, 32'h1 << i);
            rd(BASE + A_B0);
        end
        wr(BASE + A_DDR, 32'h0);
    endtask
endclass


// ============================================================================
//  T1-4  미사용 비트 누설
//    DDR 에서 실제로 쓰이는 비트는 [31] 과 [6:0] 뿐. [30:7] 은 어디에도 안 간다.
//    bit31 을 0 으로 두는 것이 중요 — 세우면 전체 소등이라 다른 영향을 못 본다.
// ============================================================================
class seq_t1_unused_bits extends fnd_base_seq;
    `uvm_object_utils(seq_t1_unused_bits)
    function new(string name = "seq_t1_unused_bits"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T1-4 : DDR unused bits [30:7]", UVM_LOW)
        wr(BASE + A_B0, 32'h3332_3130);        // 뱅크0 = "0123"
        wr(BASE + A_DDR, 32'h7FFF_FF00);       // 미사용 비트만 1
        rd(BASE + A_DDR);                      // 저장은 되어야 한다
        wait_scans(2);                         // 화면은 뱅크0 정상, dp 전부 소등
        wr(BASE + A_DDR, 32'h0000_0000);
        wait_scans(1);
    endtask
endclass


// ============================================================================
//  T1-5  쓰기 → 리셋 → 재쓰기  ★
//    3번이 핵심 : 16바이트를 전부 지우는지는 미리 채워놔야만 확인된다.
// ============================================================================
class seq_t1_reset_rewrite extends fnd_base_seq;
    `uvm_object_utils(seq_t1_reset_rewrite)
    function new(string name = "seq_t1_reset_rewrite"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T1-5 : 1) fill all with non-zero", UVM_LOW)
        wr(BASE + A_DDR, 32'h8000_003C);
        fill_banks();
        read_all();

        `uvm_info("SEQ", "T1-5 : 2) reset", UVM_LOW)
        vif.do_reset(5);

        `uvm_info("SEQ", "T1-5 : 3) all must read 0", UVM_LOW)
        read_all();

        `uvm_info("SEQ", "T1-5 : 4) writes must work again", UVM_LOW)
        fill_banks();
        read_all();
    endtask
endclass


// ============================================================================
//  T1-7  프로토콜 위반 입력
//    SETUP 과 ACCESS 에 다른 값을 꽂아, DUT 가 어느 시점의 값으로 동작하는지 본다.
//    확인하는 것은 두 가지 —
//      1) 샘플링 시점 : ACCESS 값으로 동작하는가
//      2) SETUP 값 무시 : SETUP 값이 어딘가 남아 섞이지 않는가
// ============================================================================
class seq_t1_proto_viol extends fnd_base_seq;
    `uvm_object_utils(seq_t1_proto_viol)
    function new(string name = "seq_t1_proto_viol"); super.new(name); endfunction

    task viol(bit [31:0] s_addr, bit [31:0] s_data, bit s_wr,
              bit [31:0] a_addr, bit [31:0] a_data, bit a_wr);
        apb_item it = apb_item::type_id::create("viol");
        start_item(it);
        it.addr = s_addr;  it.data = s_data;  it.write = s_wr;
        it.viol_en   = 1'b1;
        it.acc_addr  = a_addr;  it.acc_data = a_data;  it.acc_write = a_wr;
        finish_item(it);
    endtask

    task body();
        `uvm_info("SEQ", "T1-7 : addr changed (SETUP 0x000 -> ACCESS 0x004)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        fill_banks();
        viol(BASE + A_DDR, 32'hDEAD_BEEF, 1'b1,
             BASE + A_B0,  32'hDEAD_BEEF, 1'b1);
        read_all();            // ODR 뱅크0 이 바뀌고 DDR 은 그대로여야 한다

        `uvm_info("SEQ", "T1-7 : data changed (SETUP 0xAAAA.. -> ACCESS 0xBBBB..)", UVM_LOW)
        viol(BASE + A_B1, 32'hAAAA_AAAA, 1'b1,
             BASE + A_B1, 32'hBBBB_BBBB, 1'b1);
        read_all();            // 0xBBBB_BBBB 가 들어가야 한다

        `uvm_info("SEQ", "T1-7 : dir changed (SETUP WR -> ACCESS RD)", UVM_LOW)
        viol(BASE + A_B2, 32'hCCCC_CCCC, 1'b1,
             BASE + A_B2, 32'hCCCC_CCCC, 1'b0);
        read_all();            // 쓰기가 일어나면 안 된다
    endtask
endclass


// ============================================================================
//  T2  APB 프로토콜
//    T2-1 이 가장 중요 : SETUP 에서 써지면 모든 쓰기가 두 번 일어난다.
// ============================================================================
class seq_t2_protocol extends fnd_base_seq;
    `uvm_object_utils(seq_t2_protocol)
    function new(string name = "seq_t2_protocol"); super.new(name); endfunction

    task body();
        wr(BASE + A_DDR, 32'h0);
        fill_banks();
        read_all();

        `uvm_info("SEQ", "T2-1 : SETUP only (no PENABLE) -> must NOT write", UVM_LOW)
        wr(BASE + A_DDR, 32'hFFFF_FFFF, APB_SETUP_ONLY);
        wr(BASE + A_B0,  32'hFFFF_FFFF, APB_SETUP_ONLY);
        read_all();

        `uvm_info("SEQ", "T2-2 : PSEL=0 with PENABLE=1 -> must NOT write", UVM_LOW)
        wr(BASE + A_DDR, 32'hEEEE_EEEE, APB_NO_PSEL);
        wr(BASE + A_B1,  32'hEEEE_EEEE, APB_NO_PSEL);
        read_all();

        `uvm_info("SEQ", "T2-3 : reads must not modify registers", UVM_LOW)
        repeat (3) read_all();
    endtask
endclass


// ============================================================================
//  T3  주소 오류
//    4번(전체 스냅샷 비교)을 빼면 안 된다.
//    잘못된 주소만 읽어 0 이 나오는 것으로는 다른 레지스터가 망가졌는지 모른다.
//
//  [주의] fnd_DDR 과 reg_file 이 아직 PADDR[7:0] 로 디코딩하고 있으면
//         T3-1 의 0x2000_3100 쓰기가 DDR 로 들어가 테스트가 실패한다.
//         그것이 이 테스트가 잡으려는 바로 그 버그다.
// ============================================================================
class seq_t3_addr extends fnd_base_seq;
    `uvm_object_utils(seq_t3_addr)
    function new(string name = "seq_t3_addr"); super.new(name); endfunction

    task bad_write(bit [31:0] addr, string note);
        `uvm_info("SEQ", $sformatf("  bad-address write 0x%08h  (%s)", addr, note), UVM_LOW)
        wr(addr, 32'hDEAD_BEEF);
        rd(addr);          // 읽으면 0 이어야 한다
        read_all();        // ★ 전체 스냅샷 비교
    endtask

    task body();
        `uvm_info("SEQ", "T3 : address errors", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        fill_banks();
        read_all();

        `uvm_info("SEQ", "T3-1 : upper address bits", UVM_LOW)
        bad_write(32'h2000_3100, "[11:0]=0x100");
        bad_write(32'h2000_3104, "[11:0]=0x104");

        `uvm_info("SEQ", "T3-2 : unaligned addresses", UVM_LOW)
        bad_write(BASE + 12'h001, "unaligned");
        bad_write(BASE + 12'h003, "unaligned");
        bad_write(BASE + 12'h005, "unaligned");
        bad_write(BASE + 12'h00f, "unaligned");
        bad_write(BASE + 12'h013, "unaligned");

        `uvm_info("SEQ", "T3-3 : out of range", UVM_LOW)
        bad_write(BASE + 12'h014, "out of range");
        bad_write(BASE + 12'h020, "out of range");
        bad_write(BASE + 12'h0FC, "out of range");
        bad_write(BASE + 12'hFFC, "out of range");
    endtask
endclass


// ============================================================================
//  T4  세트 선택
// ============================================================================
class seq_t4_set_switch extends fnd_base_seq;
    `uvm_object_utils(seq_t4_set_switch)
    function new(string name = "seq_t4_set_switch"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T4-0 : set switch 0->1->2->3", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        wr(BASE + A_B0, 32'h3332_3130);   // "0123"
        wr(BASE + A_B1, 32'h6463_6241);   // "Abcd"
        wr(BASE + A_B2, 32'h2020_2D2D);   // "--__"
        wr(BASE + A_B3, 32'h5550_4C48);   // "HLPU"

        for (int s = 0; s < 4; s++) begin
            wr(BASE + A_DDR, s);
            wait_scans(2);                 // 한 바퀴 돌며 네 자리 모두 확인
            `uvm_info("SEQ", $sformatf("  set %0d checked", s), UVM_LOW)
        end

        `uvm_info("SEQ", "T4-1 : set switch must not affect storage", UVM_LOW)
        read_all();

        `uvm_info("SEQ", "T4-2 : full cycle 0->1->2->3->0, back to first", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        wait_scans(2);
        read_all();

        `uvm_info("SEQ", "T4-3 : same set selected twice (low priority)", UVM_LOW)
        wr(BASE + A_DDR, 32'h1);
        wait_scans(1);
        wr(BASE + A_DDR, 32'h1);
        wait_scans(2);
        wr(BASE + A_DDR, 32'h0);
        wait_scans(1);
    endtask
endclass


// ============================================================================
//  T4-4  스캔 도중 세트 전환 (tearing)
//
//  ds_sel = 1 시점에 세트를 바꾸면 한 프레임에 두 세트가 섞인다.
//    AN0        : 이전 세트로 이미 표시됨
//    AN1 ~ AN3  : 새 세트로 표시
//
//  보드에서는 1 프레임(실물 5 ms) 섞임이라 눈에 보이지 않는다.
//  이 테스트의 가치는 버그를 잡는 것보다
//  "이 설계는 tearing 을 허용한다" 를 문서에 못 박는 데 있다.
//
//  [주의] 스코어보드는 쓰기 직후 SETTLE 클럭 동안 출력 비교를 쉬므로
//         섞임 자체를 에러로 잡지는 않는다. 로그로 관측하는 용도다.
// ============================================================================
class seq_t4_tearing extends fnd_base_seq;
    `uvm_object_utils(seq_t4_tearing)
    function new(string name = "seq_t4_tearing"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T4-4 : set switch mid-scan (observe tearing)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        wr(BASE + A_B0, 32'h3332_3130);   // 세트0 "0123"
        wr(BASE + A_B1, 32'h6463_6241);   // 세트1 "Abcd"
        wait_scans(2);

        for (int target = 0; target < 4; target++) begin
            wr(BASE + A_DDR, 32'h0);
            wait_scans(2);
            `uvm_info("SEQ", $sformatf("  switch set 0->1 at ds_sel=%0d", target), UVM_LOW)
            wait_ds(target[1:0]);
            wr(BASE + A_DDR, 32'h1);
            wait_scans(2);
        end
        wr(BASE + A_DDR, 32'h0);
        wait_scans(1);
    endtask
endclass


// ============================================================================
//  T5  폰트 변환 전수 (ASCII 256개)
//
//  ODR 은 한 번에 4바이트가 들어가므로 4개씩 묶어 64회면 256개를 전부 돈다.
//  64회 × (쓰기 3클럭 + 스캔 40클럭) ≈ 2,800 클럭. 사실상 공짜.
//  한 워드가 네 자리로 분배되는 것까지 함께 검증된다.
//  경계값(0x2F 0x3A 0x40 0x47 0x5A 0x60 0x7B)이 자동으로 포함된다.
// ============================================================================
class seq_t5_font extends fnd_base_seq;
    `uvm_object_utils(seq_t5_font)
    function new(string name = "seq_t5_font"); super.new(name); endfunction

    task body();
        bit [31:0] w;
        `uvm_info("SEQ", "T5 : ASCII 0x00-0xFF exhaustive (64 x 4 bytes)", UVM_LOW)
        wr(BASE + A_DDR, 32'h0000_0000);   // 세트0, dp 없음, off 없음
        for (int g = 0; g < 64; g++) begin
            w = { 8'(g*4 + 3), 8'(g*4 + 2), 8'(g*4 + 1), 8'(g*4 + 0) };
            wr(BASE + A_B0, w);
            wait_scans(1);                  // 네 자리 모두 관측
        end
        `uvm_info("SEQ", "T5 : exhaustive done", UVM_LOW)
    endtask
endclass


// ============================================================================
//  T6  DP 전수
//    dp_pos 16 × blink_en 2 = 32 조합. 각각 blink 양쪽 위상을 본다.
//
//    DDR[6]   = blink_en
//    DDR[5:2] = dp_pos
//    DDR[1:0] = 세트
//    dp 는 active-low. 0 이 점등.
//
//    blink_en=1 이고 blink=0 인 구간에서 dp 는 전부 1(소등) 이다.
//    "켜짐 ↔ 꺼짐" 이 아니라 "정상 ↔ 전부 소등".
// ============================================================================
class seq_t6_dp extends fnd_base_seq;
    `uvm_object_utils(seq_t6_dp)
    function new(string name = "seq_t6_dp"); super.new(name); endfunction

    task body();
        bit [31:0] d;
        `uvm_info("SEQ", "T6 : dp_pos 16 x blink_en 2 exhaustive", UVM_LOW)
        wr(BASE + A_B0, 32'h3332_3130);
        for (int blink_en = 0; blink_en < 2; blink_en++) begin
            for (int pos = 0; pos < 16; pos++) begin
                d = (blink_en << 6) | (pos << 2);
                wr(BASE + A_DDR, d);
                // blink 한 주기 = SCANS*DIV*2. 양쪽 위상을 다 보려면 그 이상.
                wait_scans(blink_en ? 5 : 2);
            end
        end

        `uvm_info("SEQ", "T6-A : disp_off=1 + blink_en=1 -> off wins", UVM_LOW)
        wr(BASE + A_DDR, 32'h8000_007C);
        wait_scans(5);

        `uvm_info("SEQ", "T6-C : dp pattern must not depend on set", UVM_LOW)
        wr(BASE + A_B1, 32'h6463_6241);
        for (int s = 0; s < 4; s++) begin
            wr(BASE + A_DDR, 32'h0000_003C | s);   // dp 전부 점등 + 세트 s
            wait_scans(2);
        end
        wr(BASE + A_DDR, 32'h0);
        wait_scans(1);
    endtask
endclass


// ============================================================================
//  T7  On / Off (DDR[31])
//
//  off 중에도 PRDATA 는 ODR 값을 그대로 내보낸다.
//  disp_off 가 ascii 만 막고 PRDATA 경로는 건드리지 않기 때문.
//  "off 가 무엇을 끄고 무엇을 안 끄는가" 의 경계를 긋는 것이 목적이다.
// ============================================================================
class seq_t7_onoff extends fnd_base_seq;
    `uvm_object_utils(seq_t7_onoff)
    function new(string name = "seq_t7_onoff"); super.new(name); endfunction

    task body();
        `uvm_info("SEQ", "T7-0 : all dp on -> off", UVM_LOW)
        wr(BASE + A_B0, 32'h3332_3130);
        wr(BASE + A_B1, 32'h6463_6241);
        wr(BASE + A_DDR, 32'h0000_003C);     // dp 전부 점등
        wait_scans(2);
        wr(BASE + A_DDR, 32'h8000_003C);     // off
        wait_scans(2);
        read_all();                          // PRDATA 는 영향 없어야 한다

        `uvm_info("SEQ", "T7-1 : switch set while off -> new set on resume", UVM_LOW)
        wr(BASE + A_DDR, 32'h8000_0001);     // off 상태로 세트 1
        wait_scans(2);
        wr(BASE + A_DDR, 32'h0000_0001);     // on
        wait_scans(2);

        `uvm_info("SEQ", "T7-2 : write ODR while off -> new value on resume", UVM_LOW)
        wr(BASE + A_DDR, 32'h8000_0000);     // off, 세트 0
        wr(BASE + A_B0,  32'h5550_4C48);     // off 중에 새 값
        read_all();                          // 저장은 되어야 한다
        wait_scans(2);
        wr(BASE + A_DDR, 32'h0000_0000);     // on → 바로 "HLPU"
        wait_scans(2);

        `uvm_info("SEQ", "T7-3 : change dp_pos while off -> dp stays 1", UVM_LOW)
        wr(BASE + A_DDR, 32'h8000_0000);
        wait_scans(1);
        wr(BASE + A_DDR, 32'h8000_003C);
        wait_scans(2);
        wr(BASE + A_DDR, 32'h0000_0000);
        wait_scans(1);
    endtask
endclass


// ============================================================================
//  T8  타임베이스
//    DIV=10, SCANS=4 기준
//      ds_sel 1칸 = 10,  한 바퀴 = 40,  blink 토글 = 40,  blink 주기 = 80
//    SCANS 는 4의 배수여야 한다 (ds_sel = ds_sel_reg[1:0] 이므로).
// ============================================================================
class seq_t8_timebase extends fnd_base_seq;
    `uvm_object_utils(seq_t8_timebase)
    function new(string name = "seq_t8_timebase"); super.new(name); endfunction

    task body();
        bit [1:0] prev, cur;
        int unsigned cyc, n;
        `uvm_info("SEQ", "T8 : measure ds_sel period", UVM_LOW)
        wr(BASE + A_DDR, 32'h0);
        wr(BASE + A_B0, 32'h3332_3130);
        wait_scans(1);

        // ds_sel 이 바뀌는 간격을 센다
        @(posedge vif.PCLK);
        prev = ds_now();
        cyc  = 0;
        n    = 0;
        repeat (SCANS * DIV * 3) begin
            @(posedge vif.PCLK);
            cyc++;
            cur = ds_now();
            if (cur != prev) begin
                if (n > 0 && cyc != DIV)
                    `uvm_error("T8", $sformatf("ds_sel held for %0d clocks (expected %0d)", cyc, DIV))
                prev = cur;
                cyc  = 0;
                n++;
            end
        end
        `uvm_info("SEQ", $sformatf("T8 : %0d ds_sel transitions observed, interval %0d clocks OK", n, DIV), UVM_LOW)
    endtask

    function bit [1:0] ds_now();
        case (vif.fnd_com)
            4'b1110: return 2'd0;
            4'b1101: return 2'd1;
            4'b1011: return 2'd2;
            default: return 2'd3;
        endcase
    endfunction
endclass
