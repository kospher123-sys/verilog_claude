`timescale 1ns / 1ps

import rv32i_pkg::*;

module rv32i_datapath (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] instr_q,   // from Instruction Register (not live ROM output)
    input  logic        pc_en,
    input  logic        rf_we,
    input  logic        branch,
    input  logic		    jal,
    input  logic		    jalr,
    input  logic        alusrc,
    input  logic [ 3:0] alu_control,
    input  logic [ 2:0] wbsrc,
    output logic [31:0] pc,

    input  logic [31:0] rdata,
    output logic [31:0] addr,
    output logic [31:0] wdata
);

    logic [31:0] RD1, RD2;
    logic [31:0] alu_result, imm_ext, alusrc_mux, wb_mux;
    logic [31:0] pc_imm, pc_4;
    logic b_taken;
		// decode
		logic [31:0] decrd1,decrd2,decimm_ext;

		// execute
		logic [31:0] exealu, exerd2;

		// mem to writeback
		logic [31:0] memwb;

    // NOTE: addr / wdata are only guaranteed valid during the FIRST MEM cycle.
    //       wreq / rreq act as the valid strobe and the APB requester latches
    //       PADDR / PWDATA in its IDLE state at that edge. exealu / exerd2 are
    //       overwritten afterwards, which is harmless as long as that contract holds.
    assign addr = exealu;
    assign wdata = exerd2;

		// MEM to WB
    register U_MEMWB(
        .*,
        .d(rdata),
        .q(memwb)
    );


    // instruction decode
    register_file U_REG_FILE (
        .*,
        .RA1(instr_q[19:15]),
        .RA2(instr_q[24:20]),
        .WA (instr_q[11:7]),
        .WD (wb_mux),
        .RD1(RD1),
        .RD2(RD2)
    );

    imm_extends U_IMM_EXTENDS (
        .instr  (instr_q),
        .imm_ext(imm_ext)
    );

    register U_DECRD1(
        .*,
        .d(RD1),
        .q(decrd1)
    );
    register U_DECRD2(
        .*,
        .d(RD2),
        .q(decrd2)
    );
    register U_DECIMM(
        .*,
        .d(imm_ext),
        .q(decimm_ext)
    );

    // execute
    mux_2x1 U_ALUSRCMUX (
        .sel(alusrc),
        .in0(decrd2),
        .in1(decimm_ext),
        .mux_out(alusrc_mux)
    );

    alu U_ALU (
        .in1        (decrd1),
        .in2        (alusrc_mux),
        .alu_control(alu_control),
        .b_taken    (b_taken),
        .alu_result (alu_result)
    );

    mux_wb U_MUX_WB (
        .sel    (wbsrc),
        .in0    (alu_result),
        .in1    (memwb),
        .in2    (decimm_ext),
        .in3    (pc_imm),
        .in4    (pc_4),
        .mux_out(wb_mux)
    );

    register U_EXEALU(
        .*,
        .d(alu_result),
        .q(exealu)
    );

    register U_EXERD2(
        .*,
        .d(decrd2),
        .q(exerd2)
    );

		// EXE  to FET CH
    program_counter U_PROGRAM_COUNTER (
        .*,
        .enable (pc_en),
        .b_taken(b_taken),
        .branch (branch),
        .jal    (jal),
        .jalr   (jalr),
        .rd1    (RD1),
        .pc_imm (pc_imm),
        .pc_4   (pc_4),
        .imm_ext(imm_ext)
    );


endmodule

module register(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] d,
    output logic [31:0] q
);

    always_ff @(posedge clk, negedge rst_n) begin
        if(!rst_n) q <= 0;
        else q <= d;
    end
endmodule

module register_en (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        enable,
    input  logic [31:0] d,
    output logic [31:0] q
);

    always_ff @(posedge clk, negedge rst_n) begin
        if(!rst_n) q <= 32'd0;
        else if(enable) q <= d;
    end
endmodule

module register_file (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        rf_we,
    input  logic [ 4:0] RA1,
    input  logic [ 4:0] RA2,
    input  logic [ 4:0] WA,
    input  logic [31:0] WD,
    output logic [31:0] RD1,
    output logic [31:0] RD2
);

    logic [31:0] register_file[1:31];

     // To initial for trestbench
                 `ifdef SIM_DEBUG               // for simulation
                         `ifdef VIVADO
                                integer i;
                                initial begin
                                           for (i =1; i<32; i++) begin
                                         register_file[i] = i;
                                    end
                                end
                        `endif
                `endif

    always_ff @(posedge clk) begin
			`ifdef SIM_DEBUG
        `ifdef VCS
            if(!rst_n) begin
                for (int i=1; i<32;i++) register_file[i] <= i;
                //register_file[17] <= -32'd1;
                //register_file[16] <= 32'hff00aa55;
                //register_file[15] <= 32'h80000001;
            end
            else
        `endif
			`endif
        if (rf_we) begin
            if(WA!=0)begin
            register_file[WA] <= WD;
            end
        end
    end

    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
endmodule

module alu (
    input logic [31:0] in1,
    input logic [31:0] in2,
    input  logic [ 3:0] alu_control,    //    10                   ? -> funct3 +  funct7
    output logic                            b_taken,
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
                alu_result = in1 << in2[4:0];   //                                                        32                           5                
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

    always_comb begin
    b_taken = 1'b0;
        case (alu_control[2:0])
            BEQ : begin
                if(in1 == in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
            BNE : begin
                if(in1 != in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
            BLT : begin
                if(signed'(in1) < signed'(in2)) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
            BGE : begin
                if(signed'(in1) >= signed'(in2)) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
            BLTU: begin
                if(in1 < in2) b_taken = 1'b1;
                else b_taken = 1'b0;
            end
            BGEU: begin
                if(in1 >= in2) b_taken = 1'b1;
                else b_taken = 1'b0;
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
            OP_ILTYPE, OP_ITYPE, OP_JLTYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:20]};
            end
            OP_BTYPE : begin
                imm_ext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            OP_ULTYPE, OP_UATYPE : begin
                imm_ext = {{instr[31:12]},12'b0};
            end
						OP_JTYPE : begin
								imm_ext = {{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};//i think instr[31]is needed but he doest
						end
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

module mux_wb (
    input  logic [ 2:0] sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [31:0] in3,
    input  logic [31:0] in4,
    output logic [31:0] mux_out
);

    always_comb begin
        mux_out = 32'd0;
        case (sel)
            3'b000: mux_out = in0;
            3'b001: mux_out = in1;
            3'b010: mux_out = in2;
            3'b011: mux_out = in3;
            3'b100: mux_out = in4;
        endcase
    end

endmodule


module program_counter (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        enable,
    input  logic        b_taken,
    input  logic        branch,
	input  logic		jal,
	input  logic		jalr,
	input  logic [31:0] rd1,
    input  logic [31:0] imm_ext,
	output logic [31:0]	pc_4,
    output logic [31:0] pc_imm,
    output logic [31:0] pc
);

    logic [31:0] pc_jalr;
    logic [31:0] pc_next;

    mux_2x1 U_PC_JAL_MUX(
				.sel		 (jalr),
        .in0     (pc),
        .in1     (rd1),
        .mux_out (pc_jalr)
    );

    pc_alu U_PC_IMM (
        .in1      (pc_jalr),
        .in2      (imm_ext),
        .pc_result(pc_imm)
    );

    pc_alu U_PC_4 (
        .in1      (pc),
        .in2      (32'd4),
        .pc_result(pc_4)
    );

    mux_2x1 U_PCSRC_MUX(
        .sel     ((b_taken & branch)|jal),
        .in0     (pc_4),
        .in1     (pc_imm & ~1),
        .mux_out (pc_next)
    );

    // pc_en is asserted in EXECUTE, where b_taken / branch / jal / jalr are
    // already valid, so pc_next can be captured directly. The former U_EXEPC
    // staging register is no longer needed.
    register_pc U_REGISTER_PC (
        .*,
        .enable (enable),
        .pc_d   (pc_next),
        .pc_q   (pc)
    );


endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        enable,
    input  logic [31:0] pc_d,
    output logic [31:0] pc_q
);

    always_ff @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            pc_q <= 32'd0;
        end else begin
            if(enable) begin
                pc_q <= pc_d;
            end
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
