// ============================================================================
//  fnd_driver.sv  —  APB 드라이버
//
//  시퀀서에서 받은 apb_item 을 실제 핀 흔들기로 바꾼다.
//  CPU 와 apb_requester 가 하던 일을 여기서 대신한다.
//  → 그래서 유닛 레벨 UVM 에는 CPU 도 ROM 도 펌웨어도 필요 없다.
//
//  [경쟁 조건을 피하는 규칙]
//    모든 신호 변경은  @(posedge) 직후에 비블로킹(<=) 으로 한다.
//    그러면 신호는 "엣지 직후 ~ 다음 엣지" 구간 내내 안정하고,
//    모니터가 @(posedge) 에서 읽는 값은 항상 그 안정된 값이다.
//    (clocking block 을 쓰지 않고도 레이스가 생기지 않는다)
//
//    IDLE   : PSEL=0, PENABLE=0
//    SETUP  : PSEL=1, PENABLE=0        ← 한 클럭
//    ACCESS : PSEL=1, PENABLE=1        ← 한 클럭, 이 구간 끝 엣지에서 DUT 가 쓴다
// ============================================================================

class fnd_driver extends uvm_driver #(apb_item);

    `uvm_component_utils(fnd_driver)

    virtual fnd_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fnd_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "fnd_driver: no virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        set_idle();
        forever begin
            seq_item_port.get_next_item(req);
            drive(req);
            // item_done() 에 인자를 넘기면 UVM 이 그것을 '응답'으로 응답 큐에 넣는다.
            // 시퀀스가 get_response() 를 부르지 않으면 큐(기본 깊이 8)가 넘쳐
            // "Response queue overflow" 에러가 쏟아진다. 응답을 쓰지 않으므로 인자 없이 부른다.
            seq_item_port.item_done();
        end
    endtask

    // 버스를 놓는다
    task set_idle();
        vif.PSEL    <= 1'b0;
        vif.PENABLE <= 1'b0;
        vif.PWRITE  <= 1'b0;
        vif.PADDR   <= '0;
        vif.PWDATA  <= '0;
    endtask

    task drive(apb_item it);
        case (it.kind)
            APB_SETUP_ONLY : drive_setup_only(it);
            APB_NO_PSEL    : drive_no_psel(it);
            default        : drive_normal(it);
        endcase
    endtask

    // ------------------------------------------------------------------
    //  정상 트랜잭션
    // ------------------------------------------------------------------
    task drive_normal(apb_item it);

        // ---- IDLE ----  (APB_BACK2BACK 이면 건너뛴다 : T1-6)
        if (it.kind != APB_BACK2BACK) begin
            @(posedge vif.PCLK);
            set_idle();
        end

        // ---- SETUP ----
        @(posedge vif.PCLK);
        vif.PSEL    <= 1'b1;
        vif.PENABLE <= 1'b0;
        vif.PADDR   <= it.addr;
        vif.PWDATA  <= it.data;
        vif.PWRITE  <= it.write;

        // ---- ACCESS ----
        //  T1-7 : viol_en 이면 여기서 주소·데이터·방향을 바꿔 꽂는다.
        //         SETUP 과 ACCESS 의 값이 다를 때 DUT 가 어느 쪽을 쓰는지 드러난다.
        @(posedge vif.PCLK);
        vif.PENABLE <= 1'b1;
        if (it.viol_en) begin
            vif.PADDR  <= it.acc_addr;
            vif.PWDATA <= it.acc_data;
            vif.PWRITE <= it.acc_write;
        end

        // ---- 완료 엣지 ----
        //  이 엣지에서 DUT 가 쓰기를 수행하고, 모니터도 이 엣지에서 관측한다.
        //  wait state 가 있는 컴플리터를 대비해 PREADY 를 확인한다.
        forever begin
            @(posedge vif.PCLK);
            if (vif.PREADY === 1'b1) break;
        end

        // PRDATA 는 엣지 직전 값이 유효하다. 비블로킹 반영 전에 읽는다.
        it.rdata = vif.PRDATA;

        vif.PENABLE <= 1'b0;
        if (it.kind != APB_BACK2BACK) vif.PSEL <= 1'b0;
    endtask

    // ------------------------------------------------------------------
    //  T2-1 : SETUP 만 유지하고 PENABLE 을 올리지 않는다
    //         기대 — 레지스터가 바뀌면 안 된다.
    //         이 경우가 깨지면 모든 쓰기가 두 번 일어난다.
    // ------------------------------------------------------------------
    task drive_setup_only(apb_item it);
        @(posedge vif.PCLK);
        set_idle();
        @(posedge vif.PCLK);
        vif.PSEL    <= 1'b1;
        vif.PENABLE <= 1'b0;
        vif.PADDR   <= it.addr;
        vif.PWDATA  <= it.data;
        vif.PWRITE  <= it.write;
        repeat (3) @(posedge vif.PCLK);
        set_idle();
        @(posedge vif.PCLK);
    endtask

    // ------------------------------------------------------------------
    //  T2-2 : PSEL=0 인데 PENABLE=1
    // ------------------------------------------------------------------
    task drive_no_psel(apb_item it);
        @(posedge vif.PCLK);
        set_idle();
        @(posedge vif.PCLK);
        vif.PSEL    <= 1'b0;
        vif.PENABLE <= 1'b1;
        vif.PADDR   <= it.addr;
        vif.PWDATA  <= it.data;
        vif.PWRITE  <= it.write;
        repeat (2) @(posedge vif.PCLK);
        set_idle();
        @(posedge vif.PCLK);
    endtask

endclass
