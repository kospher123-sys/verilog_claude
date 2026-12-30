`timescale 1ns / 1ps
// ============================================================
//  apb_gpi : 입력 전용 GPIO (PSELx[2], 0x2000_1000)
//  0x00 : DDR (입력 허용, 1 이면 그 비트를 읽음)
//  0x04 : IDR (입력 값, 읽기 전용, 2-FF 동기화)
//  보드 : SW0 ~ SW7 -> GPI[7:0]
// ============================================================
module apb_gpi (
	input  logic        PCLK,
	input  logic        PRESETn,

	input  logic [31:0] PADDR,
	input  logic [31:0] PWDATA,
	input  logic        PWRITE,
	input  logic        PSEL,
	input  logic        PENABLE,
	output logic [31:0] PRDATA,
	output logic        PREADY,

	input  logic [ 7:0] GPI
);

	logic [7:0] DDR;
	logic [7:0] IDR;
	logic [7:0] gpi_sync_ff1;

	// 기다림 없이 바로 응답
	assign PREADY = PSEL & PENABLE;

	// 레지스터 쓰기 : DDR 만 (IDR 은 읽기 전용)
	always_ff @(posedge PCLK, negedge PRESETn) begin
		if (!PRESETn) begin
			DDR <= 8'h00;
		end else if (PSEL & PENABLE & PWRITE & !PADDR[2]) begin
			DDR <= PWDATA[7:0];
		end
	end

	// 2-FF 동기화 : 허용(DDR = 1) 된 비트만 IDR 에 저장
	always_ff @(posedge PCLK, negedge PRESETn) begin
		if (!PRESETn) begin
			gpi_sync_ff1 <= 8'h00;
			IDR          <= 8'h00;
		end else begin
			gpi_sync_ff1 <= GPI & DDR;		// 1단 FF
			IDR          <= gpi_sync_ff1;	// 2단 FF
		end
	end

	// 레지스터 읽기
	always_comb begin
		PRDATA = 32'd0;
		case (PADDR[2])
			1'b0: PRDATA = {24'd0, DDR};
			1'b1: PRDATA = {24'd0, IDR};
		endcase
	end

endmodule
