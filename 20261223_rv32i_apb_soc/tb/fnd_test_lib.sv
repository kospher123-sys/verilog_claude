// ============================================================================
//  fnd_test_lib.sv  —  테스트 모음
//
//  테스트 하나 = 시나리오 하나.
//  UVM_TESTNAME 으로 골라 돌린다.
//
//    xsim top_sim -R -testplusarg "UVM_TESTNAME=test_t1_bank_cross"
// ============================================================================

class fnd_base_test extends uvm_test;

    `uvm_component_utils(fnd_base_test)

    fnd_env        env;
    virtual fnd_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = fnd_env::type_id::create("env", this);
        if (!uvm_config_db#(virtual fnd_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "test: no virtual interface")
        // 시퀀스가 꺼내 쓸 수 있게 다시 등록
        uvm_config_db#(virtual fnd_if)::set(this, "*", "vif", vif);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    // 자식 테스트가 이 시퀀스를 채운다
    virtual function uvm_sequence #(apb_item) get_seq();
        return null;
    endfunction

    task run_phase(uvm_phase phase);
        uvm_sequence #(apb_item) s;
        phase.raise_objection(this);

        vif.do_reset(5);
        repeat (5) @(posedge vif.PCLK);

        s = get_seq();
        if (s == null) `uvm_fatal("NOSEQ", "no sequence specified")
        s.start(env.agt.sqr);

        repeat (20) @(posedge vif.PCLK);
        phase.drop_objection(this);
    endtask

endclass


// ---- 개별 테스트 ----------------------------------------------------------
`define FND_TEST(TNAME, SNAME)                                              \
class TNAME extends fnd_base_test;                                          \
    `uvm_component_utils(TNAME)                                             \
    function new(string name, uvm_component parent);                        \
        super.new(name, parent);                                            \
    endfunction                                                             \
    virtual function uvm_sequence #(apb_item) get_seq();                    \
        SNAME s = SNAME::type_id::create(`"SNAME`");                        \
        return s;                                                           \
    endfunction                                                             \
endclass

`FND_TEST(test_t0_reset,          seq_t0_reset)
`FND_TEST(test_t0_reset_wr,       seq_t0_reset_during_write)
`FND_TEST(test_t0_async_reset,    seq_t0_async_reset)
`FND_TEST(test_t1_basic,          seq_t1_basic)
`FND_TEST(test_t1_bank_cross,     seq_t1_bank_cross)
`FND_TEST(test_t1_lane,           seq_t1_lane)
`FND_TEST(test_t1_walking,        seq_t1_walking)
`FND_TEST(test_t1_unused_bits,    seq_t1_unused_bits)
`FND_TEST(test_t1_reset_rewrite,  seq_t1_reset_rewrite)
`FND_TEST(test_t1_proto_viol,     seq_t1_proto_viol)
`FND_TEST(test_t2_protocol,       seq_t2_protocol)
`FND_TEST(test_t3_addr,           seq_t3_addr)
`FND_TEST(test_t4_set_switch,     seq_t4_set_switch)
`FND_TEST(test_t4_tearing,        seq_t4_tearing)
`FND_TEST(test_t5_font,           seq_t5_font)
`FND_TEST(test_t6_dp,             seq_t6_dp)
`FND_TEST(test_t7_onoff,          seq_t7_onoff)
`FND_TEST(test_t8_timebase,       seq_t8_timebase)


// ---- 전체 회귀 ------------------------------------------------------------
//  전체 회귀가 몇 분에 끝나는지가 실무 기준이다.
//  10분을 넘으면 아무도 돌리지 않고, 돌리지 않으면 회귀가 아니다.
// ---------------------------------------------------------------------------
class test_regression extends fnd_base_test;

    `uvm_component_utils(test_regression)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        seq_t0_reset              s0;
        seq_t0_async_reset        s0b;
        seq_t1_basic              s1;
        seq_t1_bank_cross         s2;
        seq_t1_lane               s3;
        seq_t1_walking            s4;
        seq_t1_unused_bits        s5;
        seq_t1_reset_rewrite      s6;
        seq_t1_proto_viol         s7;
        seq_t2_protocol           s8;
        seq_t3_addr               s9;
        seq_t4_set_switch         s10;
        seq_t4_tearing            s11;
        seq_t5_font               s12;
        seq_t6_dp                 s13;
        seq_t7_onoff              s14;
        seq_t8_timebase           s15;

        phase.raise_objection(this);
        vif.do_reset(5);
        repeat (5) @(posedge vif.PCLK);

        s0  = seq_t0_reset         ::type_id::create("s0");   s0 .start(env.agt.sqr);
        s0b = seq_t0_async_reset   ::type_id::create("s0b");  s0b.start(env.agt.sqr);
        s1  = seq_t1_basic         ::type_id::create("s1");   s1 .start(env.agt.sqr);
        s2  = seq_t1_bank_cross    ::type_id::create("s2");   s2 .start(env.agt.sqr);
        s3  = seq_t1_lane          ::type_id::create("s3");   s3 .start(env.agt.sqr);
        s4  = seq_t1_walking       ::type_id::create("s4");   s4 .start(env.agt.sqr);
        s5  = seq_t1_unused_bits   ::type_id::create("s5");   s5 .start(env.agt.sqr);
        s6  = seq_t1_reset_rewrite ::type_id::create("s6");   s6 .start(env.agt.sqr);
        s7  = seq_t1_proto_viol    ::type_id::create("s7");   s7 .start(env.agt.sqr);
        s8  = seq_t2_protocol      ::type_id::create("s8");   s8 .start(env.agt.sqr);
        s9  = seq_t3_addr          ::type_id::create("s9");   s9 .start(env.agt.sqr);
        s10 = seq_t4_set_switch    ::type_id::create("s10");  s10.start(env.agt.sqr);
        s11 = seq_t4_tearing       ::type_id::create("s11");  s11.start(env.agt.sqr);
        s12 = seq_t5_font          ::type_id::create("s12");  s12.start(env.agt.sqr);
        s13 = seq_t6_dp            ::type_id::create("s13");  s13.start(env.agt.sqr);
        s14 = seq_t7_onoff         ::type_id::create("s14");  s14.start(env.agt.sqr);
        s15 = seq_t8_timebase      ::type_id::create("s15");  s15.start(env.agt.sqr);

        repeat (20) @(posedge vif.PCLK);
        phase.drop_objection(this);
    endtask

    function void end_of_elaboration_phase(uvm_phase phase);
        // 회귀에서는 토폴로지 출력을 생략한다
    endfunction

endclass
