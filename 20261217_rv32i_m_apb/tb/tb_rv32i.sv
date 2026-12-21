`timescale 1ns / 1ps

import rv32i_pkg::*;

module tb_rv32i ();

    logic clk=0, rst_n=0;
    integer i;

    rv32i_top DUT (.*,.GPO(),.GPI());

                `ifdef VCS
                  always #5 clk = ~clk;
        
                        initial begin
                                $fsdbDumpfile("wave.fsdb");
                                $fsdbDumpvars(0);
                        end
                `endif

    initial begin
        #5;
        rst_n=0;
        #15;
        rst_n=1;
        // for (i =1; i<32; i++) begin
        //     DUT.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[i] = i;
        // end
        
        //for (i =1; i<256; i++) begin
        //    DUT.U_DATA_MEM.data_memory[i] = 8'hee;
        //end
        // { DUT.U_DATA_MEM.data_memory[211],DUT.U_DATA_MEM.data_memory[210],DUT.U_DATA_MEM.data_memory[209],DUT.U_DATA_MEM.data_memory[208]} = 32'h7a7b7c7d;
        // { DUT.U_DATA_MEM.data_memory[207],DUT.U_DATA_MEM.data_memory[206],DUT.U_DATA_MEM.data_memory[205],DUT.U_DATA_MEM.data_memory[204]} = 32'h8a8b8c8d;


        #25000;

        $finish;
    end

endmodule
