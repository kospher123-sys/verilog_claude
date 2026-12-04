`timescale 1ns / 1ps
module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:15];       //테스트에 용이, 데이터 저장에 용이 하기 위해  word 얼라인 ㅅ가용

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

        // x7 = x5 ㅁ x6
        // instr_rom[ 0] = 32'h00128433;   // ADD  x8,  x5, x1    0xFFFFFFFF + 1
        // instr_rom[ 1] = 32'h401284b3;   // SUB  x9,  x5, x1    0xFFFFFFFF - 1
        // instr_rom[ 2] = 32'h00129533;   // SLL  x10, x5, x1              << 1
        // instr_rom[ 3] = 32'h003295b3;   // SLL  x11, x5, x3              << 32
        // instr_rom[ 4] = 32'h0003a633;   // SLT  x12, x7, x0    -1 < 0
        // instr_rom[ 5] = 32'h0003b6b3;   // SLTU x13, x7, x0    0xFFFFFFFF < 0
        // instr_rom[ 6] = 32'h00434733;   // XOR  x14, x6, x4
        // instr_rom[ 7] = 32'h0012d7b3;   // SRL  x15, x5, x1              >> 1
        // instr_rom[ 8] = 32'h0032d833;   // SRL  x16, x5, x3              >> 32
        // instr_rom[ 9] = 32'h0022d8b3;   // SRL  x17, x5, x2              >> 31
        // instr_rom[10] = 32'h4012d933;   // SRA  x18, x5, x1              >>> 1
        // instr_rom[11] = 32'h4032d9b3;   // SRA  x19, x5, x3              >>> 32
        // instr_rom[12] = 32'h4022da33;   // SRA  x20, x5, x2              >>> 31
        // instr_rom[13] = 32'h00436ab3;   // OR   x21, x6, x4
        // instr_rom[14] = 32'h00437b33;   // AND  x22, x6, x4
    end

    assign instr = instr_rom[instr_addr[31:2]];     // lsb 2비트를 버려서  나누기 4

endmodule
