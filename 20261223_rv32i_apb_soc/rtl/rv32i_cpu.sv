`timescale 1ns / 1ps


module rv32i_cpu
    import rv32i_pkg::*;
(
    input  logic        clk,
    input  logic        rst_n,
		
    input  logic [31:0] instr,
    output logic [31:0] instr_addr,

    input  logic [31:0] rdata,
    output logic [31:0] wdata,
    output logic [31:0] addr,
    output logic [ 2:0] itype,

		input  logic			  READY,
		output logic			  wreq,
		output logic			  rreq
);

		logic				pc_en;
		logic				fetch_en;
    logic       rf_we;
    logic       branch;
    logic [3:0] alu_control;
    logic       alusrc;
    logic [2:0] wbsrc;
		logic				jal,jalr;

		// Instruction Register (IR)
		// PC is updated at the end of EXECUTE, so instr already holds the
		// current instruction during FETCH. fetch_en latches it here, and the
		// IR keeps it frozen through MEM/WB while instr already shows the next one.
		logic [31:0] instr_q;

    register_en U_INSTR_REG (
        .clk   (clk),
        .rst_n (rst_n),
        .enable(fetch_en),
        .d     (instr),
        .q     (instr_q)
    );

    rv32i_control_unit U_RC32I_CONTROL_UNIT (
        .*,
        .opcode     (instr_q[6:0]),
        .funct3     (instr_q[14:12]),
        .funct7     (instr_q[31:25]),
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
