`timescale 1ns / 1ps
import rv32i_pkg::*;

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,
                output logic                     branch,
                output logic                     jal,
                output logic                     jalr,
    output logic       alusrc,
    output logic [3:0] alu_control,
    output logic [2:0] wbsrc,
    output logic [2:0] itype,   //data memory command for SB, SH, SW, LB, LH, LW, etc
    output logic       dwe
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

    always_comb begin
        rf_we       = 1'b0;
        alusrc      = 1'b0;
                                branch                  = 1'b0;
                                jal                                     = 1'b0;
                                jalr                            = 1'b0;
        alu_control = 4'b0_000;  //default - funct[5],funct3 : ADD
        wbsrc       = 3'b000;
        itype       = 3'b000;
        dwe         = 1'b0;

        case (opcode)
            OP_RTYPE: begin  //R-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b0;
                alu_control = {funct7[5], funct3};
                wbsrc       = 3'b000;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_STYPE: begin  //S-Type
                rf_we       = 1'b0;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 3'b000;
                itype       = funct3;
                dwe         = 1'b1;
            end
            OP_ILTYPE: begin  //IL-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 3'b001;
                itype       = funct3;
                dwe         = 1'b0;
            end
            OP_ITYPE: begin  //I-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b1;
                if(funct3 != 3'b101) alu_control = {1'b0,funct3};
                else alu_control = {funct7[5],funct3};
                wbsrc       = 3'b000;
                itype       = funct3;
                dwe         = 1'b0;
            end
            OP_BTYPE: begin  //B-Type
                rf_we       = 1'b0;
                                                                branch                  = 1'b1;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b0;
                alu_control = {1'b0,funct3};
                wbsrc       = 3'b000;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_ULTYPE: begin  //UL-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b010;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_UATYPE: begin  //UA-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b0;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b011;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_JTYPE: begin  //J-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b1;
                                                                jalr                            = 1'b0;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b100;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_JLTYPE: begin  //JL-Type
                rf_we       = 1'b1;
                                                                branch                  = 1'b0;
                                                                jal                                     = 1'b1;
                                                                jalr                            = 1'b1;
                alusrc      = 1'b0;
                alu_control = ADD;
                wbsrc       = 3'b100;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
        endcase
    end

endmodule
