`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

package uart_rx_pkg;
// uart seq item
typedef enum bit [1:0] {
    FASTER,
    NORMAL,
    SLOWER
} kind_e;

parameter BAUD_CLK = (100_000_000/9600);
parameter BAUD_PERIOD = BAUD_CLK * 10 ;
parameter BAUD_FASTER = BAUD_PERIOD - (BAUD_PERIOD/20) ;
parameter BAUD_SLOWER = BAUD_PERIOD + (BAUD_PERIOD/20) ;

endpackage

`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

import uart_rx_pkg::*; //테스트 탑모듈 안에넣으면 에러뜸 왠지는 모름 아마 패키지 공부해야할듯 
// uart interface decleation
interface uart_interface (
    input clk
);
    logic       rst;
    logic       rx;
    logic       rx_done;
    logic [7:0] rx_data;
endinterface

class uart_seq_item extends uvm_sequence_item;
    rand bit [7:0] send_data;
    rand bit [9:0] interval;
    kind_e         kind;
    bit            rst;
    logic          rx_done;
    logic    [7:0] rx_data;

    `uvm_object_utils_begin(uart_seq_item)
        `uvm_field_int(send_data, UVM_ALL_ON)
        `uvm_field_int(interval, UVM_ALL_ON)
        `uvm_field_enum(kind_e, kind, UVM_ALL_ON)  //*인자 뭐임
    `uvm_object_utils_end

    function new(string name = "u_item");
        super.new(name);
    endfunction

    virtual function void debug_print(string name);
        `uvm_info(name, $sformatf(
                  "send_data = %d, interval = %d, kind = %d, rst = %d, 
                  rx_done = %d, rx_data = %d",
                  send_data, interval,kind,rst,rx_done,rx_data), UVM_MEDIUM)
    endfunction

endclass

// sequence
class uart_rx_sequence extends uvm_sequence #(uart_seq_item);
    `uvm_object_utils(uart_rx_sequence)
    uart_seq_item seq_item;

    int run_count = 2;
    function new(string name = "uart_rx_sequence");
        super.new();
    endfunction

    task body();
    `uvm_info("SEQ"," body phase !!",UVM_LOW)
            seq_item = uart_seq_item::type_id::create("seq_item");
        repeat(run_count) begin
            start_item(seq_item);
            if(!seq_item.randomize())begin
                `uvm_fatal("SEQ"," fatal - randomize fail !!")
            end
            seq_item.debug_print("SEQ");
            finish_item(seq_item);
        end
    endtask
endclass

class uart_rx_driver extends uvm_driver #(uart_seq_item);
    `uvm_component_utils(uart_rx_driver)
    uart_seq_item seq_item;
    virtual uart_interface uart_vif;

    function new(string name = "drv",uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("DRV", "build phase !", UVM_LOW)
        if (!(uvm_config_db#(virtual uart_interface)::get(
                this, "", "uart_vif", uart_vif
            ))) begin
            `uvm_fatal(get_name(),
                       "uvm fatal error can't access uart_interface")
        end
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        // to reset dut
        uart_vif.rst = 1;
        uart_vif.rx = 1;
        @(negedge uart_vif.clk);
        @(negedge uart_vif.clk);
        uart_vif.rst = 0;

        // dut operating
        forever begin
            seq_item_port.get_next_item(seq_item);
            @(negedge uart_vif.clk);
            uart_vif.rst = 0;

            // call uart_sender task
            // baud kind mormal test
            uart_sender(seq_item.send_data, NORMAL);

            for(int i=0; i<(seq_item.interval/10); i++) begin
                #10;
            end

            seq_item_port.item_done(seq_item);
        end
    endtask

    // arg : send_data, baud rate mode : kind {FASTER, NORMAL, SLOWER}
    task uart_sender(bit [7:0] send_data, kind_e kind);
        uart_vif.rx = 0;
        if (kind == NORMAL) #(BAUD_PERIOD);
        else if (kind == FASTER) #(BAUD_FASTER);
        else #(BAUD_SLOWER);

        for (int i =0; i<8; i++)begin
            uart_vif.rx = send_data[i];
            if (kind == NORMAL) #(BAUD_PERIOD);
            else if (kind == FASTER) #(BAUD_FASTER);
            else #(BAUD_SLOWER);
        end

        uart_vif.rx = 1;
        if (kind == NORMAL) #(BAUD_PERIOD);
        else if (kind == FASTER) #(BAUD_FASTER);
        else #(BAUD_SLOWER);
    endtask
endclass

class uart_rx_monitor_in extends uvm_monitor;
    `uvm_component_utils(uart_rx_monitor_in)
    // analysis port
    uvm_analysis_port #(uart_seq_item) in_port;

    uart_seq_item seq_item;
    virtual uart_interface uart_vif;

    function new(string name = "mon_in", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("DRV", "build phase !", UVM_LOW)
        if (!(uvm_config_db#(virtual uart_interface)::get(
                this, "", "uart_vif", uart_vif
            ))) begin
            `uvm_fatal(get_name(),
                       "uvm fatal error can't access uart_interface")
        end
        in_port = new("in_port",this);
    endfunction

    // uart_rx_collector : to collect rx data
    task uart_rx_collector(output bit [7:0] expect_send_data);
        #(BAUD_PERIOD/2);
        for (int i=0 ; i < 8 ; i++) begin
            #(BAUD_PERIOD);
            expect_send_data[i] = uart_vif.rx;
        end
        #(BAUD_PERIOD);
    endtask

    // mon_in run task
    // 1. to collect rx data
    // 2. calculate :uart normal case frame period
    // 3. to excute scb, cov write_in(seq_item)
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        `uvm_info("MON_IN", " run phase !", UVM_LOW)
        seq_item = uart_seq_item::type_id::create("seq_item");
        forever begin
            // check rx == 0
            wait(!uart_vif.rx);
            uart_rx_collector(seq_item.send_data);
            seq_item.interval = 0;
            seq_item.rst = uart_vif.rst;
            seq_item.kind = NORMAL;
            in_port.write(seq_item);
        end
    endtask

    
endclass

class uart_rx_monitor_out extends uvm_monitor;
    `uvm_component_utils(uart_rx_monitor_out)
    uart_seq_item seq_item;
    virtual uart_interface uart_vif;
    uvm_analysis_port #(uart_seq_item) out_port;

    function new(string name = "mon_out", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("DRV", "build phase !", UVM_LOW)
        if (!(uvm_config_db#(virtual uart_interface)::get(
                this, "", "uart_vif", uart_vif
            ))) begin
            `uvm_fatal(get_name(),
                       "uvm fatal error can't access uart_interface")
        end
        out_port = new("out_port",this);
    endfunction

    // mon_out run task
    // 1. to wait rx_done 1 -> rx_data read -> excute scb write
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        `uvm_info("MON_OUT", " run phase !", UVM_LOW)
        seq_item = uart_seq_item::type_id::create("seq_item");
        forever begin
            // check rx == 0
            @(uart_vif.rx_done);
            seq_item.rx_done = uart_vif.rx_done;
            seq_item.rx_data = uart_vif.rx_data;
            seq_item.interval = 0;
            seq_item.rst = uart_vif.rst;
            seq_item.kind = NORMAL;            
            out_port.write(seq_item);
        end
    endtask
endclass

// uart rx in agent
class uart_rx_agent_in extends uvm_agent;
    `uvm_component_utils(uart_rx_agent_in)
    uart_seq_item                  seq_item;
    uart_rx_driver                 drv;
    uart_rx_monitor_in             mon_in;
    uvm_sequencer #(uart_seq_item) sqr;

    function new(string name = "agt_in", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("agt_in", "buil phase !", UVM_LOW)
        drv = uart_rx_driver::type_id::create("drv", this);
        mon_in = uart_rx_monitor_in::type_id::create("mon_in", this);
        sqr = uvm_sequencer#(uart_seq_item)::type_id::create(
            "sqr", this);  //* create에도 파라미터 라이즈
    endfunction


    // TLM
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info("AGT_IN"," connect phase ! ",UVM_LOW)
        // uvm_sequencer sqr_item_export -> driver seq_item_port
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass

class uart_rx_agent_out extends uvm_agent;
    `uvm_component_utils(uart_rx_agent_out)
    uart_seq_item u_item;
    uart_rx_monitor_out mon_out;


    function new(string name = "agt_out", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("agt_out", "buil phase !", UVM_LOW)
        mon_out = uart_rx_monitor_out::type_id::create("mon_out", this);
    endfunction
    
endclass

// `uvm_analysis_imp_decl(_in)
// `uvm_analysis_imp_decl(_out)
class uart_rx_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(uart_rx_scoreboard)
    uart_seq_item seq_item;
    uvm_analysis_imp_in #(uart_seq_item,uart_rx_scoreboard) imp_in;
    uvm_analysis_imp_out #(uart_seq_item,uart_rx_scoreboard) imp_out;

    function new(string name = "scb",uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("SCB"," build phase !", UVM_LOW)
        imp_in = new("imp_in",this);
        imp_out = new("imp_out",this);
    endfunction

    logic [7:0] expect_data=0;
    int pass_cnt =0,fail_cnt=0,total_cnt=0;

    virtual function void write_in(uart_seq_item seq_item);
        // store expect data
        expect_data = seq_item.send_data;
        seq_item.debug_print("SCB");
    endfunction

    virtual function void write_out(uart_seq_item t);
        // store expect data
        total_cnt++;
        if(expect_data == t.send_data)begin
            pass_cnt++;
        end else begin
            fail_cnt++;
        end
        seq_item.debug_print("SCB");
    endfunction

endclass

class uart_rx_environment extends uvm_env;
    `uvm_component_utils(uart_rx_environment)
    uart_rx_agent_in agt_in;
    uart_rx_agent_out agt_out;
    uart_rx_scoreboard scb;

    function new(string name="env", uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("ENV"," build phase !",UVM_LOW)
        agt_in = uart_rx_agent_in::type_id::create("agt_in",this);
        agt_out = uart_rx_agent_out::type_id::create("agt_out",this);
        scb = uart_rx_scoreboard::type_id::create("scb",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt_in.mon_in.in_port.connect(scb.imp_in);
        agt_in.mon_out.out_port.connect(scb.imp_out);
    endfunction
endclass

class uvm_test_uart extends uvm_test;
    `uvm_component_utils(uvm_test_uart)
    uart_rx_environment env;
    uart_rx_sequence seq;

    function new(string name ="uvm_test_uart", uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = uart_rx_environment :: type_id::create("env",this);
        seq = uart_rx_sequence :: type_id::create("seq",this);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        `uvm_info("uvm test run"," run phase !",UVM_LOW)
        phase.raise_objection(this);
        seq.start(env.agt_in.sqr);
        phase.drop_objection(this);
        #10;
    endtask

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_root::get().print_topology();
    endfunction
endclass

module tb_uart_uvm ();
    logic clk = 0;
    uart_interface uart_if (clk);

    uart DUT (
        .clk(clk),
        .rst(uart_if.rst),
        .rx(uart_if.rx),
        .rx_done(uart_if.rx_done),
        .rx_data(uart_if.rx_data)
    );

    always #5 clk = ~clk;

    initial begin
        uvm_config_db #(virtual uart_interface)::set(null,"*","uart_vif",uart_if);
        run_test("uvm_test_uart");
        $finish;
    end

endmodule
