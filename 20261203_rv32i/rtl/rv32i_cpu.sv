`timescale 1ns / 1ps
module rv32i_cpu (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    output logic [31:0] instr_addr
);

    logic rf_we;
    logic [9:0] alu_control;

    rv32i_control_unit U_RC32I_CONTROL_UNIT (
        .opcode     (instr[6:0]),
        .funct3     (instr[14:12]),
        .funct7     (instr[31:25]),
        .rf_we      (rf_we),
        .alu_control(alu_control)
    );

    rv32i_datapath U_RV32I_DATAPATH (
        .*,
        .rf_we      (rf_we),
        .alu_control(alu_control),
        .pc         (instr_addr)
    );

endmodule
