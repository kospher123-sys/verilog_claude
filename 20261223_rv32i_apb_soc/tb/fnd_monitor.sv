// ============================================================================
//  fnd_monitor.sv  —  APB 모니터 / 출력 모니터 / 리셋 모니터
//
//  모니터는 신호를 "보기만" 한다. 절대 구동하지 않는다.
//  관측한 것을 트랜잭션으로 만들어 analysis port 로 뿌리고,
//  스코어보드가 그것을 받아 기대값과 비교한다.
// ============================================================================

// ----------------------------------------------------------------------------
//  APB 모니터
//  PSEL & PENABLE & PREADY 가 1 인 클럭 엣지 = 트랜잭션 완료 시점
//  그 엣지의 PADDR/PWDATA/PWRITE 가 DUT 가 실제로 쓴 값이다.
// ----------------------------------------------------------------------------
class fnd_apb_monitor extends uvm_monitor;

    `uvm_component_utils(fnd_apb_monitor)

    virtual fnd_if vif;
    uvm_analysis_port #(apb_item) ap;
    uvm_analysis_port #(bit)      rst_ap;   // 0=리셋 시작, 1=리셋 해제

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap     = new("ap",     this);
        rst_ap = new("rst_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fnd_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "fnd_apb_monitor: no virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        fork
            collect_apb();
            collect_reset();
        join
    endtask

    task collect_apb();
        apb_item it;
        forever begin
            @(posedge vif.PCLK);
            if (vif.PRESETn !== 1'b1) continue;
            if (vif.PSEL === 1'b1 && vif.PENABLE === 1'b1 && vif.PREADY === 1'b1) begin
                it        = apb_item::type_id::create("mon_item");
                it.addr   = vif.PADDR;
                it.data   = vif.PWDATA;
                it.write  = vif.PWRITE;
                it.rdata  = vif.PRDATA;
                ap.write(it);
            end
        end
    endtask

    task collect_reset();
        forever begin
            @(negedge vif.PRESETn);
            rst_ap.write(1'b0);
            @(posedge vif.PRESETn);
            rst_ap.write(1'b1);
        end
    endtask

endclass


// ----------------------------------------------------------------------------
//  FND 출력 모니터
//
//  w_ds_sel 은 내부 신호라 포트로 나오지 않는다.
//  대신 fnd_com 에서 역산한다 — decoder_2x4 가 1대1 대응이라 복원이 정확하다.
//      1110 → 0,  1101 → 1,  1011 → 2,  0111 → 3
// ----------------------------------------------------------------------------
class fnd_out_monitor extends uvm_monitor;

    `uvm_component_utils(fnd_out_monitor)

    virtual fnd_if vif;
    uvm_analysis_port #(fnd_out_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fnd_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "fnd_out_monitor: no virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        fnd_out_item it;
        forever begin
            @(posedge vif.PCLK);
            if (vif.PRESETn !== 1'b1) continue;
            it          = fnd_out_item::type_id::create("out_item");
            it.fnd_com  = vif.fnd_com;
            it.dp       = vif.dp;
            it.fnd_font = vif.fnd_font;
            it.ds_sel   = com2ds(vif.fnd_com);
            ap.write(it);
        end
    endtask

    function bit [1:0] com2ds(bit [3:0] com);
        case (com)
            4'b1110: return 2'd0;
            4'b1101: return 2'd1;
            4'b1011: return 2'd2;
            4'b0111: return 2'd3;
            default: begin
                `uvm_error("COM", $sformatf("fnd_com is not one-cold : %4b", com))
                return 2'd0;
            end
        endcase
    endfunction

endclass
