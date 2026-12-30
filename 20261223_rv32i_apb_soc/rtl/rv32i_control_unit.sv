`timescale 1ns / 1ps
//`include "./pkg/rv32i_pkg.sv"
import rv32i_pkg::*;

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst_n,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       pc_en,     // EXECUTE : latch next PC
    output logic       fetch_en,  // FETCH   : latch instruction register
    output logic       rf_we,
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       alusrc,
    output logic [3:0] alu_control,
    output logic [2:0] wbsrc,
    output logic [2:0] itype,
	
		input  logic			 READY,
		output logic			 wreq,
		output logic			 rreq
);
`ifdef SIGNAL_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e iltype_dbg;
    btype_e  btype_dbg;
    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg  = rtype_e'(alu_control);
    assign stype_dbg  = stype_e'(funct3);
    assign iltype_dbg = iltype_e'(funct3);
    assign btype_dbg  = btype_e'(funct3);
`endif

    state_e c_state, n_state;

    // FSM
    always_ff @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            c_state <= FETCH;
        end else begin
            c_state <= n_state;
        end
    end

    always_comb begin
        n_state = c_state;
        case (c_state)
            FETCH: begin
                n_state = DECODE;
            end
            DECODE: begin
                n_state = EXECUTE;
            end
            EXECUTE: begin
                if ((opcode == OP_STYPE) || (opcode == OP_ILTYPE)) begin
                    n_state = MEM;
                end else begin
                    n_state = FETCH;
                end
            end
            MEM: begin
							// wait READY
								if (READY) begin
									if (opcode == OP_ILTYPE) n_state = WB;
									else n_state = FETCH;
								end
            end
            WB: begin
                n_state = FETCH;
            end
        endcase
    end

    always_comb begin
        pc_en       = 1'b0;
        fetch_en    = 1'b0;
        rf_we       = 1'b0;
        alusrc      = 1'b0;
        branch      = 1'b0;
        jal         = 1'b0;
        jalr        = 1'b0;
        alu_control = 4'b0_000;
        wbsrc       = 3'b000;
        itype       = 3'b000;
				wreq				= 1'b0;
				rreq				= 1'b0;
        case (c_state)
            FETCH: begin
                pc_en       = 1'b0;
                fetch_en    = 1'b1;
                rf_we       = 1'b0;
                branch      = 1'b0;
                jal         = 1'b0;
                jalr        = 1'b0;
                alusrc      = 1'b0;
                alu_control = 4'b0_000;
                wbsrc       = 3'b000;
                itype       = 3'b000;
								wreq				= 1'b0;
								rreq				= 1'b0;
            end
            DECODE: begin
                pc_en       = 1'b0;
                rf_we       = 1'b0;
                branch      = 1'b0;
                jal         = 1'b0;
                jalr        = 1'b0;
                alusrc      = 1'b0;
                alu_control = 4'b0_000;
                wbsrc       = 3'b000;
                itype       = 3'b000;
								wreq				= 1'b0;
								rreq				= 1'b0;
            end
            EXECUTE: begin
                pc_en = 1'b1;
								wreq				= 1'b0;
								rreq				= 1'b0;
                case (opcode)
                    OP_RTYPE: begin  //R-Type
                        rf_we       = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b0;
                        alu_control = {funct7[5], funct3};
                        wbsrc       = 3'b000;
                        itype       = 3'b000;
                    end
                    OP_STYPE: begin  //S-Type
                        rf_we       = 1'b0;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b1;
                        alu_control = ADD;
                        wbsrc       = 3'b000;
                        itype       = funct3;
                    end
                    OP_ILTYPE: begin  //IL-Type
                        rf_we       = 1'b0;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b1;
                        alu_control = ADD;
                        wbsrc       = 3'b001;
                        itype       = funct3;
                    end
                    OP_ITYPE: begin  //I-Type
                        rf_we  = 1'b1;
                        branch = 1'b0;
                        jal    = 1'b0;
                        jalr   = 1'b0;
                        alusrc = 1'b1;
                        if (funct3 != 3'b101) alu_control = {1'b0, funct3};
                        else alu_control = {funct7[5], funct3};
                        wbsrc = 3'b000;
                        itype = funct3;
                    end
                    OP_BTYPE: begin  //B-Type
                        rf_we       = 1'b0;
                        branch      = 1'b1;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b0;
                        alu_control = {1'b0, funct3};
                        wbsrc       = 3'b000;
                        itype       = 3'b000;
                    end
                    OP_ULTYPE: begin  //UL-Type
                        rf_we       = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b010;
                        itype       = 3'b000;
                    end
                    OP_UATYPE: begin  //UA-Type
                        rf_we       = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alusrc      = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b011;
                        itype       = 3'b000;
                    end
                    OP_JTYPE: begin  //J-Type
                        rf_we       = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b1;
                        jalr        = 1'b0;
                        alusrc      = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b100;
                        itype       = 3'b000;
                    end
                    OP_JLTYPE: begin  //JL-Type
                        rf_we       = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b1;
                        jalr        = 1'b1;
                        alusrc      = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b100;
                        itype       = 3'b000;
                    end
                endcase
            end  // execute end
            MEM: begin
                pc_en       = 1'b0;
                rf_we       = 1'b0;
                branch      = 1'b0;
                jal         = 1'b0;
                jalr        = 1'b0;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b000;
                itype       = funct3;
								if(!READY)begin
									if (opcode == OP_STYPE) wreq				= 1'b1;
									else rreq				= 1'b1;
								end
            end
            WB: begin
                pc_en       = 1'b0;
                rf_we       = 1'b1;
                branch      = 1'b0;
                jal         = 1'b0;
                jalr        = 1'b0;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b001;
                itype       = funct3;
								wreq				= 1'b0;
								rreq				= 1'b0;
            end
        endcase
    end

endmodule
