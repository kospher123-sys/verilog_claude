`timescale 1ns / 1ps
import rv32i_pkg::*;

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,
    output logic       alusrc,
    output logic [3:0] alu_control,
    output logic       wbsrc,
    output logic [2:0] itype,   //data memory command for SB, SH, SW, LB, LH, LW, etc
    output logic       dwe
);
`ifdef SIM_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e  iltype_dbg;
    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg  = rtype_e'(alu_control);
    assign stype_dbg  = stype_e'(funct3);
    assign iltype_dbg  = iltype_e'(funct3);
`endif

    always_comb begin
        rf_we       = 1'b0;
        alusrc      = 1'b0;
        alu_control = 4'b0_000;  //default - funct[5],funct3 : ADD
        wbsrc       = 1'b0;
        itype       = 3'b000;
        dwe         = 1'b0;

        case (opcode)
            OP_RTYPE: begin  //R-Type
                rf_we       = 1'b1;
                alusrc      = 1'b0;
                alu_control = {funct7[5], funct3};
                wbsrc       = 1'b0;
                itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_STYPE: begin  //S-Type
                rf_we       = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 1'b0;
                itype       = funct3;
                dwe         = 1'b1;
            end
            OP_ILTYPE: begin  //IL-Type
                rf_we       = 1'b1;
                alusrc      = 1'b1;
                alu_control = ADD;
                wbsrc       = 1'b1;
                itype       = funct3;
                dwe         = 1'b0;
            end
            OP_ITYPE: begin  //I-Type
                rf_we       = 1'b1;
                alusrc      = 1'b1;
                if(funct3 != 3'b101) alu_control = {1'b0,funct3};
                else alu_control = {funct7[5],funct3};
                wbsrc       = 1'b0;
                itype       = funct3;
                dwe         = 1'b0;
            end
        endcase
    end

endmodule
