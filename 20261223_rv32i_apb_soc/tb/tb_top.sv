// ============================================================================
//  tb_top.sv  —  최상위 테스트벤치
//
//  여기에 있는 것은 셋뿐이다.
//    1) 클럭
//    2) DUT (fnd_controller) 와 인터페이스 연결
//    3) run_test() 호출
//
//  CPU 도 apb_requester 도 instr_rom 도 없다.
//  드라이버가 APB 를 직접 때리기 때문이다.
// ============================================================================
`timescale 1ns / 1ps

module tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import fnd_uvm_pkg::*;

    // ---- 시뮬레이션용 타임베이스 ----
    //  실물은 DIV=125_000, SCANS=200 → blink 한 주기 5천만 클럭(500 ms)
    //  시뮬에서는 못 돌리므로 줄인다. SCANS 는 반드시 4의 배수.
    localparam int unsigned TB_DIV   = 10;
    localparam int unsigned TB_SCANS = 4;

    logic PCLK = 1'b0;

    fnd_if fif (.PCLK(PCLK));

    // ---- 클럭 (100 MHz) ----
    //  fif.clk_en 이 0 이면 토글을 멈춘다. T0-1 에서 쓴다.
    initial begin
        forever begin
            #5;
            if (fif.clk_en) PCLK = ~PCLK;
        end
    end

    // ---- DUT ----
    //  fnd_controller 에 DIV / SCANS 파라미터를 뚫어 두어야 한다.
    //  (rtl_patch.md 참고)
    fnd_controller #(
        .DIV   (TB_DIV),
        .SCANS (TB_SCANS)
    ) DUT (
        .PCLK     (PCLK),
        .PRESETn  (fif.PRESETn),
        .PWRITE   (fif.PWRITE),
        .PENABLE  (fif.PENABLE),
        .PSEL     (fif.PSEL),
        .PADDR    (fif.PADDR),
        .PWDATA   (fif.PWDATA),
        .PREADY   (fif.PREADY),
        .PRDATA   (fif.PRDATA),
        .fnd_com  (fif.fnd_com),
        .dp       (fif.dp),
        .fnd_font (fif.fnd_font)
    );

    // ---- UVM 시작 ----
    initial begin
        uvm_config_db#(virtual fnd_if)::set(null, "*", "vif", fif);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top",       "DIV",    TB_DIV);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top",       "SCANS",  TB_SCANS);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top.env.sb","SCANS",  TB_SCANS);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top.env.sb","SETTLE", 2);

        run_test("test_regression");
    end

    // ---- 파형 (필요할 때만) ----
    //  전수 테스트에서 덤프를 켜면 10배 느려지고 파일이 GB 로 불어난다.
    //  실패한 케이스만 +dump 를 붙여 재현한다.
    initial begin
        if ($test$plusargs("dump")) begin
            $dumpfile("fnd_tb.vcd");
            $dumpvars(0, tb_top);
        end
    end

    // ---- 안전장치 ----
    initial begin
        #20ms;
        `uvm_fatal("TIMEOUT", "simulation exceeded 20ms")
    end

endmodule
