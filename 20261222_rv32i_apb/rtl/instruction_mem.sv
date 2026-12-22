`timescale 1ns / 1ps
module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:127];

    initial begin
                        `ifdef SIM_DEBUG
        // for testbench sttimulus
        // instruction
        // R-type
        // funct7 : rs2 : rs1 : funct3 : rd : opcode
        // x7 = x5 + x6
        // 0000000, 00110, 00101, 000, 00111, 0110011
        instr_rom[0] = 32'h006283b3;
        // x8 = x5 - x6
        // 0100000, 00110, 00101, 000, 01000, 0110011
        instr_rom[1] = 32'h40628433;
        // x9 = x2 ^ x8
        // 0000000, 01000, 00010, 100, 01001, 0110011
        instr_rom[2] = 32'h008144b3;
        // x10 = x1 << x31
        instr_rom[3] = 32'h01f09533;
        // x11 = x10 >>> x4
        instr_rom[4] = 32'h404555b3;
        // x12 = x4 >>> x2
        instr_rom[5] = 32'h40225633;
        // M[x3 + 9] =x11, mem_addr = 12
        instr_rom[6] = 32'h00b1a4a3;
        // rd(x12) = M[rs1(x3)+imm(9)][0:31]
        instr_rom[7] = 32'h0091a603;
        // lui : x14= 0x12345
        instr_rom[8] = 32'h12345737;
        // auipc : x15= pc + 0x2000_1
        instr_rom[9] = 32'h20001797;
        // jal x1, 8
        instr_rom[10] = 32'h008000ef;
        // NOP : addi x0, x0, 0
        instr_rom[11] = 32'h00000013;
        // NOP : addi x0, x0, 0
        instr_rom[12] = 32'h00000013;


        // if(x4 == x3) pc += -8
        instr_rom[13] = 32'hfe320ce3;
        // if( x4 != x3) pc += -12
        instr_rom[14] = 32'hfe321ae3;
                        `endif
                        `ifdef SIM_ROM
                                $readmemh("./rtl/rv32i_instr.rom",instr_rom);
                        `endif
    $readmemh("rv32i_instr.rom",instr_rom);
    end
    assign instr = instr_rom[instr_addr[31:2]];     // lsb 2                               4

endmodule
