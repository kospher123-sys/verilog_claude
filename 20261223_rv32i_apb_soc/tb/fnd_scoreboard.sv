// ============================================================================
//  fnd_scoreboard.sv  —  스코어보드 (기대값 비교)
//
//  세 가지 입력을 받는다.
//    1) APB 트랜잭션  → 미러 갱신 / 읽기 값 비교
//    2) FND 출력      → 폰트 · dp 비교
//    3) 리셋 이벤트   → 미러 초기화
//
//  [타이밍 주의]
//    DUT 의 레지스터는 ACCESS 엣지에 갱신된다. 같은 엣지에서 출력 모니터도
//    샘플하므로, 쓰기 직후 한두 클럭은 출력과 미러의 시점이 어긋날 수 있다.
//    경쟁을 피하기 위해 쓰기 후 SETTLE 클럭 동안은 출력 비교를 쉰다.
//    (즉시성 검증은 T4 시퀀스에서 따로 한다)
// ============================================================================

`uvm_analysis_imp_decl(_apb)
`uvm_analysis_imp_decl(_out)
`uvm_analysis_imp_decl(_rst)

class fnd_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fnd_scoreboard)

    uvm_analysis_imp_apb #(apb_item,     fnd_scoreboard) apb_imp;
    uvm_analysis_imp_out #(fnd_out_item, fnd_scoreboard) out_imp;
    uvm_analysis_imp_rst #(bit,          fnd_scoreboard) rst_imp;

    fnd_ref_model ref_m;

    // ---- 타임베이스 추적 (blink 는 포트로 안 나와 직접 센다) ----
    //  ds_sel 이 3 → 0 으로 넘어갈 때마다 한 바퀴(round).
    //  blink 는 SCANS/4 바퀴마다 토글. 리셋 직후 blink = 0.
    int unsigned SCANS = 4;
    bit [1:0]    ds_prev;
    int unsigned rounds;
    bit          first_sample;

    // ---- 출력 비교 유예 ----
    int unsigned SETTLE = 2;
    int unsigned settle_cnt;

    // ---- 스위치 ----
    bit check_out = 1'b1;    // 출력 비교 on/off
    bit in_reset  = 1'b0;

    // ---- 통계 ----
    int unsigned n_rd_ok, n_rd_err;
    int unsigned n_out_ok, n_out_err;
    int unsigned n_wr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        apb_imp = new("apb_imp", this);
        out_imp = new("out_imp", this);
        rst_imp = new("rst_imp", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ref_m = fnd_ref_model::type_id::create("ref_m");
        void'(uvm_config_db#(int unsigned)::get(this, "", "SCANS",  SCANS));
        void'(uvm_config_db#(int unsigned)::get(this, "", "SETTLE", SETTLE));
        reset_state();
    endfunction

    function void reset_state();
        ref_m.do_reset();
        ds_prev      = 2'd0;
        rounds       = 0;
        first_sample = 1'b1;
        settle_cnt   = 0;
    endfunction

    // ------------------------------------------------------------------
    //  리셋 이벤트
    // ------------------------------------------------------------------
    function void write_rst(bit v);
        if (v == 1'b0) begin
            in_reset = 1'b1;
            `uvm_info("SB", "RESET asserted - mirror cleared", UVM_MEDIUM)
        end else begin
            reset_state();
            in_reset = 1'b0;
            `uvm_info("SB", "RESET released", UVM_MEDIUM)
        end
    endfunction

    // ------------------------------------------------------------------
    //  APB 트랜잭션
    //    읽기 : 미러를 갱신하기 전에 비교 (읽기는 상태를 바꾸지 않는다)
    //    쓰기 : 비교 없이 미러만 갱신
    // ------------------------------------------------------------------
    function void write_apb(apb_item it);
        bit [31:0] exp;
        if (in_reset) return;

        if (it.write) begin
            ref_m.write_reg(it.addr, it.data);
            n_wr++;
            settle_cnt = 0;             // 출력 비교 유예 시작
            `uvm_info("SB", $sformatf("WR  addr=0x%08h data=0x%08h", it.addr, it.data),
                      UVM_HIGH)
        end else begin
            exp = ref_m.pred_prdata(it.addr);
            if (it.rdata === exp) begin
                n_rd_ok++;
                `uvm_info("SB", $sformatf("RD  addr=0x%08h  = 0x%08h  OK",
                          it.addr, it.rdata), UVM_HIGH)
            end else begin
                n_rd_err++;
                `uvm_error("SB_RD", $sformatf(
                    "READ MISMATCH  addr=0x%08h (addr[11:0]=0x%03h)  exp=0x%08h  got=0x%08h",
                    it.addr, it.addr[11:0], exp, it.rdata))
            end
        end
    endfunction

    // ------------------------------------------------------------------
    //  FND 출력
    // ------------------------------------------------------------------
    function void write_out(fnd_out_item it);
        bit [6:0] exp_font;
        bit       exp_dp, blink;

        if (in_reset) return;

        // ---- 타임베이스 추적 ----
        if (first_sample) begin
            first_sample = 1'b0;
        end else if (ds_prev == 2'd3 && it.ds_sel == 2'd0) begin
            rounds++;
        end
        ds_prev = it.ds_sel;

        blink = ((rounds / (SCANS/4)) % 2) != 0;

        // ---- 쓰기 직후 유예 ----
        if (settle_cnt < SETTLE) begin
            settle_cnt++;
            return;
        end
        if (!check_out) return;

        exp_font = ref_m.pred_font(it.ds_sel);
        exp_dp   = ref_m.pred_dp(it.ds_sel, blink);

        if (it.fnd_font === exp_font && it.dp === exp_dp) begin
            n_out_ok++;
        end else begin
            n_out_err++;
            `uvm_error("SB_OUT", $sformatf(
                "OUT MISMATCH  ds_sel=%0d blink=%0b  exp font=0x%02h dp=%0b  got font=0x%02h dp=%0b  [%s]",
                it.ds_sel, blink, exp_font, exp_dp, it.fnd_font, it.dp, ref_m.dump()))
        end
    endfunction

    // ------------------------------------------------------------------
    //  외부에서 쓰는 보조 함수
    // ------------------------------------------------------------------
    // 미러 스냅샷 비교용 — 시퀀스가 읽기로 확인하므로 보통은 쓰지 않는다
    function bit [31:0] mirror_prdata(bit [31:0] addr);
        return ref_m.pred_prdata(addr);
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf(
            "\n  ===== SCOREBOARD SUMMARY =====\n  writes      : %0d\n  read  OK    : %0d   ERR : %0d\n  output OK   : %0d   ERR : %0d\n",
            n_wr, n_rd_ok, n_rd_err, n_out_ok, n_out_err), UVM_LOW)
    endfunction

endclass
