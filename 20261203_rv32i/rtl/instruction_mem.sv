`timescale 1ns / 1ps
module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:31];       //테스트에 용이, 데이터 저장에 용이 하기 위해  word 얼라인 ㅅ가용

    initial begin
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

        instr_rom[8] = 32'h01118903;
        instr_rom[9] = 32'h01219983;
        instr_rom[10] = 32'h0131AA03;
        instr_rom[11] = 32'h0141CA83;
        instr_rom[12] = 32'h0151DB03;
        instr_rom[13] = 32'h01618B93;
        instr_rom[14] = 32'h0008AC13;
        instr_rom[15] = 32'h0008BC93;
        instr_rom[16] = 32'hFFF84D13;
        instr_rom[17] = 32'hFFF86D93;
        instr_rom[18] = 32'hFFF87E13;
        instr_rom[19] = 32'h00579E93;
        instr_rom[20] = 32'h0057DF13;
        instr_rom[21] = 32'h4057DF93;

    
    end

    assign instr = instr_rom[instr_addr[31:2]];     // lsb 2비트를 버려서  나누기 4

endmodule
