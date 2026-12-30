`timescale 1ns / 1ps
module apb_gpio (
	input  logic        PCLK,
	input  logic        PRESETn,

	// APB 쪽 (Completer)
	input  logic [31:0] PADDR,
	input  logic [31:0] PWDATA,
	input  logic        PWRITE,
	input  logic        PSEL,
	input  logic        PENABLE,
	output logic [31:0] PRDATA,
	output logic        PREADY,

	// 보드 핀 (입출력) : [3:0] LD8~11, [7:4] SW8~11
	inout  wire  [ 7:0] GPIO
);

	// 0x00 : DDR (방향, 1 : 출력, 0 : 입력)
	// 0x04 : IDR (입력 값, 읽기 전용)
	// 0x08 : ODR (출력 값)
	logic [7:0] DDR;
	logic [7:0] IDR;
	logic [7:0] ODR;

	// 입력 동기화용
	logic [7:0] gpio_sync_ff0;
	logic [7:0] gpio_sync_ff1;

	// 기다림 없이 바로 응답
	assign PREADY = PSEL & PENABLE;

	// 레지스터 쓰기 : PADDR[3:2] 로 선택 (IDR 은 쓰기 없음)
	always_ff @(posedge PCLK, negedge PRESETn) begin
		if (!PRESETn) begin			// 리셋 : 전부 입력으로 시작
			DDR <= 8'h00;
			ODR <= 8'h00;
		end else begin
			if (PSEL & PENABLE & PWRITE) begin
				case (PADDR[3:2])
					2'b00: DDR <= PWDATA[7:0];
					2'b10: ODR <= PWDATA[7:0];
				endcase
			end
		end
	end

	// 핀 출력 : DDR = 1 이면 ODR 값, DDR = 0 이면 Z (선을 놓음)
	assign GPIO[0] = DDR[0] ? ODR[0] : 1'bz;
	assign GPIO[1] = DDR[1] ? ODR[1] : 1'bz;
	assign GPIO[2] = DDR[2] ? ODR[2] : 1'bz;
	assign GPIO[3] = DDR[3] ? ODR[3] : 1'bz;
	assign GPIO[4] = DDR[4] ? ODR[4] : 1'bz;
	assign GPIO[5] = DDR[5] ? ODR[5] : 1'bz;
	assign GPIO[6] = DDR[6] ? ODR[6] : 1'bz;
	assign GPIO[7] = DDR[7] ? ODR[7] : 1'bz;

	// 입력 : 입력 핀 값만 남김 (출력 핀 자리는 0)
	always_comb begin
		gpio_sync_ff0 = GPIO & ~DDR;
	end

	// 2-FF 동기화 : 스위치는 클럭과 상관없이 바뀌므로 FF 2번 거쳐서 IDR 에 저장
	always_ff @(posedge PCLK, negedge PRESETn) begin
		if (!PRESETn) begin
			gpio_sync_ff1 <= 8'h00;
			IDR           <= 8'h00;
		end else begin
			gpio_sync_ff1 <= gpio_sync_ff0;		// 1단 FF
			IDR           <= gpio_sync_ff1;		// 2단 FF (2클럭 뒤 반영)
		end
	end

	// 레지스터 읽기 (기본값 0 : 래치 방지)
	always_comb begin
		PRDATA = 32'd0;
		case (PADDR[3:2])
			2'b00: PRDATA = {24'd0, DDR};
			2'b01: PRDATA = {24'd0, IDR};
			2'b10: PRDATA = {24'd0, ODR};
		endcase
	end

endmodule
