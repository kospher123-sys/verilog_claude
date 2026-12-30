`timescale 1ns / 1ps
// ============================================================
//  apb_gpo : 출력 전용 GPIO (PSELx[1], 0x2000_0000)
//  0x00 : DDR (출력 허용, 1 이면 그 비트를 LED 로 내보냄)
//  0x04 : ODR (출력 값)
//  보드 : GPO[7:0] -> LD0 ~ LD7
// ============================================================
module apb_gpo (
	input  logic        PCLK,
	input  logic        PRESETn,

	input  logic [31:0] PADDR,
	input  logic [31:0] PWDATA,
	input  logic        PWRITE,
	input  logic        PSEL,
	input  logic        PENABLE,
	output logic [31:0] PRDATA,
	output logic        PREADY,

	output logic [ 7:0] GPO
);

	logic [7:0] DDR;
	logic [7:0] ODR;

	// 기다림 없이 바로 응답
	assign PREADY = PSEL & PENABLE;

	// 레지스터 쓰기 : PADDR[2] 로 선택
	always_ff @(posedge PCLK, negedge PRESETn) begin
		if (!PRESETn) begin
			DDR <= 8'h00;
			ODR <= 8'h00;
		end else if (PSEL & PENABLE & PWRITE) begin
			case (PADDR[2])
				1'b0: DDR <= PWDATA[7:0];
				1'b1: ODR <= PWDATA[7:0];
			endcase
		end
	end

	// 출력 : DDR = 1 인 비트만 ODR 값, 나머지는 0 (LED 꺼짐)
	assign GPO = DDR & ODR;

	// 레지스터 읽기
	always_comb begin
		PRDATA = 32'd0;
		case (PADDR[2])
			1'b0: PRDATA = {24'd0, DDR};
			1'b1: PRDATA = {24'd0, ODR};
		endcase
	end

endmodule
