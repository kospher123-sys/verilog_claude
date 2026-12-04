`timescale 1ns / 1ps

import rv32i_pkg::*;

module rv32i_datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic        alusrc,
    input  logic [ 3:0] alu_control,
    output logic [31:0] daddr,
    output logic [31:0] dwdata,
    output logic [31:0] pc
);

    logic [31:0] RD1, RD2;
    logic [31:0] alu_result, imm_ext, alusrc_mux;

    rtype_e rtype_dbg;
    assign rtype_dbg = rtype_e'(alu_control);

    assign daddr = alu_result;
    assign dwdata = RD2;

    register_file U_REG_FILE (
        .*,
        .RA1(instr[19:15]),
        .RA2(instr[24:20]),
        .WA (instr[11:7]),
        .WD (alu_result),
        .RD1(RD1),
        .RD2(RD2)
    );

    imm_extends U_IMM_EXTENDS (
        .instr  (instr),
        .imm_ext(imm_ext)
    );

    mux_2x1 U_ALUSRCMUX (
        .sel(alusrc),
        .in0(RD2),
        .in1(imm_ext),
        .mux_out(alusrc_mux)
    );

    alu U_ALU (
        .in1        (RD1),
        .in2        (alusrc_mux),
        .alu_control(alu_control),
        .alu_result (alu_result)
    );

    program_counter U_PROGRAM_COUNTER (.*);

endmodule

module register_file (
    input  logic        clk,
    input  logic        rf_we,
    input  logic [ 4:0] RA1,
    input  logic [ 4:0] RA2,
    input  logic [ 4:0] WA,
    input  logic [31:0] WD,
    output logic [31:0] RD1,
    output logic [31:0] RD2
);

    logic [31:0] register_file[1:31];

    // // To initial for trestbench
    // integer i;
    // initial begin
    //     for (i =1; i<32; i++) begin
    //         register_file[i] = i;
    //     end
    // end

    always_ff @(posedge clk) begin
        if (rf_we) begin
            register_file[WA] <= WD;
        end
    end

    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
endmodule

module alu (
    input logic [31:0] in1,
    input logic [31:0] in2,
    input  logic [ 3:0] alu_control,    //왜 10ㅂ비트를 쓸까? -> funct3 +  funct7
    output logic [31:0] alu_result
);
    always_comb begin
        alu_result = 32'd0;
        case (alu_control)
            //funct7[5] + funct3
            ADD: begin  //ADD
                alu_result = in1 + in2;
            end
            SUB: begin  //SUB
                alu_result = in1 - in2;
            end
            XOR: begin  //XOR
                alu_result = in1 ^ in2;
            end
            OR: begin  //OR
                alu_result = in1 | in2;
            end
            AND: begin  //AND
                alu_result = in1 & in2;
            end
            SLL: begin  //SHIFT LEFT LOGICAL
                alu_result = in1 << in2[4:0];   //  시프트의 양값은 모든 비트를 쓰 지않음 32를 채울수있는 하위 5비트만 사용
            end
            SRL: begin  // SHIFT RIGHT LOGICAL
                alu_result = in1 >> in2[4:0];
            end
            SRA: begin  // SHIFT RIGHT ARITHMATIC
                alu_result = signed'(in1) >>> in2[4:0];
            end
            SLT: begin  //Set Less then
                alu_result = (signed'(in1) < signed'(in2)) ? 1 : 0;
            end
            SLTU: begin  //Set Less then (U)
                alu_result = (in1 < in2) ? 1 : 0;
            end
        endcase
    end
endmodule

module imm_extends (
    input  logic [31:0] instr,
    output logic [31:0] imm_ext
);
    always_comb begin
        imm_ext = 32'd0;
        case (instr[6:0])
            OP_STYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            // OP_RTYPE : begin

            //     end
            // OP_BTYPE : begin

            //     end
            // OP_ILTYPE: begin

            //     end
            // OP_ITYPE : begin

            //     end
        endcase
    end
endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);

    assign mux_out = (sel) ? in1 : in0;

endmodule


module program_counter (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] pc
);

    logic [31:0] pc_next;

    pc_alu U_PC_ALU (
        .in1      (pc),
        .in2      (32'd4),
        .pc_result(pc_next)
    );

    register_pc U_REGISTER_PC (
        .*,
        .pc_d(pc_next),
        .pc_q(pc)
    );


endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc_d,
    output logic [31:0] pc_q
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            pc_q <= 32'd0;
        end else begin
            pc_q <= pc_d;
        end
    end

endmodule
module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);

    assign pc_result = in1 + in2;

endmodule
