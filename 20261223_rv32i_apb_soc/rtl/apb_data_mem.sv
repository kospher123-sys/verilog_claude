`timescale 1ns / 1ps
// ============================================================
//  APB Data Memory (Completer, PSEL0)  @ 0x1000_0000 ~ 0x1000_00FF
//  - 데이터 메모리 256B, byte 배열, little-endian (낮은 byte 가 낮은 주소)
//  - 0x1000_0100 -> 내부 주소 0x00 (하위 8bit 만 사용)
//  - itype(=funct3) 로 byte/half/word, signed/unsigned 처리
// ============================================================
module apb_data_mem (
    input  logic        PCLK,
    input  logic [23:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic [ 2:0] itype,     // funct3 : 몇 byte 인지, 부호 확장 여부
    input  logic        PSEL,
    input  logic        PENABLE,
    output logic [31:0] PRDATA,
    output logic        PREADY
);

    logic [7:0] data_ram [0:255];
    logic [7:0] a0, a1, a2, a3;    // word 안의 byte 4개 주소

    assign a0 = PADDR[7:0];
    assign a1 = a0 + 8'd1;
    assign a2 = a0 + 8'd2;
    assign a3 = a0 + 8'd3;

    // 기다림 없음 : ACCESS 첫 클럭에 바로 응답
    assign PREADY = PSEL & PENABLE;

    // 쓰기 (store) : sb / sh / sw 에 따라 1, 2, 4 byte 저장
    always_ff @(posedge PCLK) begin
        if (PSEL && PENABLE && PWRITE) begin
            case (itype)
                3'b000: begin                          // SB
                    data_ram[a0] <= PWDATA[7:0];
                end
                3'b001: begin                          // SH
                    data_ram[a0] <= PWDATA[7:0];
                    data_ram[a1] <= PWDATA[15:8];
                end
                default: begin                         // SW
                    data_ram[a0] <= PWDATA[7:0];
                    data_ram[a1] <= PWDATA[15:8];
                    data_ram[a2] <= PWDATA[23:16];
                    data_ram[a3] <= PWDATA[31:24];
                end
            endcase
        end
    end

    // 읽기 (load) : lb / lh 는 부호 확장, lbu / lhu 는 0 으로 채움
    always_comb begin
        case (itype)
            3'b000:  PRDATA = {{24{data_ram[a0][7]}}, data_ram[a0]};                 // LB
            3'b001:  PRDATA = {{16{data_ram[a1][7]}}, data_ram[a1], data_ram[a0]};   // LH
            3'b100:  PRDATA = {24'd0, data_ram[a0]};                                 // LBU
            3'b101:  PRDATA = {16'd0, data_ram[a1], data_ram[a0]};                   // LHU
            default: PRDATA = {data_ram[a3], data_ram[a2], data_ram[a1], data_ram[a0]}; // LW
        endcase
    end

endmodule
