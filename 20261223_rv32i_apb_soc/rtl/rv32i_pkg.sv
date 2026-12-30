`timescale 1ns / 1ps
// ============================================================
//  rv32i_pkg : 팀 CPU(IR 버전)가 쓰는 상수 이름에 맞춘 패키지
//  - opcode, ALU 동작, 분기 조건, FSM 상태
//  - 팀원 원본 rv32i_pkg.sv 가 있으면 그 파일로 바꿔 써도 됨
// ============================================================
package rv32i_pkg;

    // opcode : 명령어 종류 (instr[6:0])
    localparam logic [6:0] OP_RTYPE  = 7'b0110011;   // R-type
    localparam logic [6:0] OP_ITYPE  = 7'b0010011;   // I-type (addi ...)
    localparam logic [6:0] OP_STYPE  = 7'b0100011;   // store
    localparam logic [6:0] OP_ILTYPE = 7'b0000011;   // load
    localparam logic [6:0] OP_BTYPE  = 7'b1100011;   // branch
    localparam logic [6:0] OP_ULTYPE = 7'b0110111;   // LUI
    localparam logic [6:0] OP_UATYPE = 7'b0010111;   // AUIPC
    localparam logic [6:0] OP_JTYPE  = 7'b1101111;   // JAL
    localparam logic [6:0] OP_JLTYPE = 7'b1100111;   // JALR

    // ALU 동작 : {funct7[5], funct3}
    localparam logic [3:0] ADD  = 4'b0000;
    localparam logic [3:0] SUB  = 4'b1000;
    localparam logic [3:0] SLL  = 4'b0001;
    localparam logic [3:0] SLT  = 4'b0010;
    localparam logic [3:0] SLTU = 4'b0011;
    localparam logic [3:0] XOR  = 4'b0100;
    localparam logic [3:0] SRL  = 4'b0101;
    localparam logic [3:0] SRA  = 4'b1101;
    localparam logic [3:0] OR   = 4'b0110;
    localparam logic [3:0] AND  = 4'b0111;

    // 분기 조건 : funct3
    localparam logic [2:0] BEQ  = 3'b000;
    localparam logic [2:0] BNE  = 3'b001;
    localparam logic [2:0] BLT  = 3'b100;
    localparam logic [2:0] BGE  = 3'b101;
    localparam logic [2:0] BLTU = 3'b110;
    localparam logic [2:0] BGEU = 3'b111;

    // 멀티사이클 FSM 상태
    typedef enum logic [2:0] {
        FETCH,
        DECODE,
        EXECUTE,
        MEM,
        WB
    } state_e;

endpackage
