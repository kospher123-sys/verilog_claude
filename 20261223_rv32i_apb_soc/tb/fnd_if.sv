// ============================================================================
//  fnd_if.sv  —  DUT 와 테스트벤치를 잇는 인터페이스
// ============================================================================
`timescale 1ns / 1ps

interface fnd_if (input logic PCLK);

    // ---- APB (요청자 → 컴플리터) ----
    logic        PRESETn;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;
    logic        PWRITE;
    logic        PSEL;
    logic        PENABLE;

    // ---- APB (컴플리터 → 요청자) ----
    logic [31:0] PRDATA;
    logic        PREADY;

    // ---- FND 출력 핀 ----
    logic [3:0]  fnd_com;
    logic        dp;
    logic [6:0]  fnd_font;

    // ---- T0-1 : 클럭을 멈춘 상태에서 리셋이 걸리는지 보기 위한 제어 ----
    //      tb_top 의 클럭 생성기가 이 비트를 본다.
    bit clk_en = 1'b1;

    // ------------------------------------------------------------------
    //  리셋 태스크
    //  테스트에서 vif.do_reset() 으로 부른다. (T0, T1-5 에서 사용)
    // ------------------------------------------------------------------
    task automatic do_reset(int unsigned cycles = 5);
        PRESETn <= 1'b0;
        PSEL    <= 1'b0;
        PENABLE <= 1'b0;
        PWRITE  <= 1'b0;
        PADDR   <= '0;
        PWDATA  <= '0;
        repeat (cycles) @(posedge PCLK);
        PRESETn <= 1'b1;
        @(posedge PCLK);
    endtask

    // 클럭을 멈춘 채로 리셋만 거는 태스크 (T0-1)
    // 비동기 리셋이라면 클럭이 없어도 레지스터가 0 이 되어야 한다.
    task automatic reset_without_clock(int unsigned ns = 100);
        clk_en  = 1'b0;      // 클럭 정지
        #(ns/2);
        PRESETn = 1'b0;      // 클럭 없이 리셋 인가
        #(ns/2);
        clk_en  = 1'b1;      // 클럭 재개
        @(posedge PCLK);
        PRESETn <= 1'b1;
        @(posedge PCLK);
    endtask

endinterface
