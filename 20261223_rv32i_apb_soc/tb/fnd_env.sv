// ============================================================================
//  fnd_env.sv  —  에이전트와 환경
// ============================================================================

typedef uvm_sequencer #(apb_item) fnd_sequencer;

// ----------------------------------------------------------------------------
//  APB 에이전트 : 시퀀서 + 드라이버 + 모니터 한 묶음
// ----------------------------------------------------------------------------
class fnd_agent extends uvm_agent;

    `uvm_component_utils(fnd_agent)

    fnd_sequencer   sqr;
    fnd_driver      drv;
    fnd_apb_monitor mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = fnd_apb_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sqr = fnd_sequencer::type_id::create("sqr", this);
            drv = fnd_driver   ::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass


// ----------------------------------------------------------------------------
//  환경 : 에이전트 + 출력 모니터 + 스코어보드
// ----------------------------------------------------------------------------
class fnd_env extends uvm_env;

    `uvm_component_utils(fnd_env)

    fnd_agent       agt;
    fnd_out_monitor out_mon;
    fnd_scoreboard  sb;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt     = fnd_agent      ::type_id::create("agt",     this);
        out_mon = fnd_out_monitor::type_id::create("out_mon", this);
        sb      = fnd_scoreboard ::type_id::create("sb",      this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agt.mon.ap    .connect(sb.apb_imp);
        agt.mon.rst_ap.connect(sb.rst_imp);
        out_mon.ap    .connect(sb.out_imp);
    endfunction

endclass
