`timescale 1ns / 1ps
module rv32i_top(
    input clk,
    input rst
    );

    logic [31:0] instr,instr_addr;


    rv32i_cpu U_RV32I_CPU(
        .*,
        .instr(instr),
        .instr_addr(instr_addr)
    );

    instruction_mem U_INSTR_ROM(
        .instr_addr(instr_addr),
        .instr(instr)
    );
endmodule
