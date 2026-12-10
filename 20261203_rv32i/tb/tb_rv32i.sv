`timescale 1ns / 1ps

import rv32i_pkg::*;

module tb_rv32i ();

    logic clk=0, rst=0;
    integer i;

    rv32i_top DUT (.*);

                `ifdef VCS
                  always #5 clk = ~clk;
        
                        initial begin
                                $fsdbDumpfile("wave.fsdb");
                                $fsdbDumpvars(0);
                        end
                `endif

    initial begin
        #5;
        rst=1;
        #15;
        rst=0;   // t=20 negedge — 다음 posedge 까지 5ns 여유
        // for (i =1; i<32; i++) begin
        //     DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[i] = i;
        // end
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[2] = 32'd31;
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[3] = 32'd32;
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[4] = 32'hffff5555;
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[5] = 32'hffffffff;
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[6] = 32'h00ff55aa;
        // DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[7] = -32'h01;
        
        //for (i =1; i<32; i++) begin
        //    DUT.U_DATA_MEM.data_memory[i] = i;
        //end

        #1000;

        $finish;
    end

endmodule
