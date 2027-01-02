`timescale 1ns / 1ps
// ============================================================
//  rv32i_top : RV32I CPU + APB 버스 + 주변장치 통합 top
//
//  PSELx[0] : RAM   0x1000_0000   apb_data_mem
//  PSELx[1] : GPO   0x2000_0000   apb_gpo
//  PSELx[2] : GPI   0x2000_1000   apb_gpi
//  PSELx[3] : GPIO  0x2000_2000   apb_gpio        (팀원 B)
//  PSELx[4] : FND   0x2000_3000   fnd_controller  (고근영)
//  PSELx[5] : UART  0x2000_4000   apb_uart        (팀원 C)
//
//  9조 팀 프로젝트 (2026-12-29 발표) — 역할 분담
//    팀원 A  CPU · APB    멀티사이클 CPU 검증, APB 프로토콜
//    팀원 B  GPIO         양방향 GPIO 설계 · 검증, rv32i_top 통합
//    고근영  FND          FND Controller 설계, 4-Digit 표시 제어 · 검증
//    팀원 C  UART · FIFO  UART TX/RX, TX/RX FIFO 설계 · 검증
//
//  CPU 는 팀 IR_PC 수정본 (명령어 레지스터 + PC 갱신 EXECUTE)
// ============================================================
module rv32i_top (
    input logic clk,
    input logic rst,  // Basys-3 BTNC (누르면 1) -> 내부에서 rst_n = ~rst

    // GPIO : [3:0] LD8~11 (출력), [7:4] SW8~11 (입력)
    inout wire [7:0] GPIO,

    // FND (7-segment)
    output logic [3:0] fnd_com,
    output logic       dp,
    output logic [6:0] fnd_font,

    // UART (USB) : tx = A18, rx = B18
    output logic tx,
    input  logic rx,

    // GPO : LD0 ~ LD7 (출력),  GPI : SW0 ~ SW7 (입력)
    output logic [7:0] GPO,
    input  logic [7:0] GPI
);

    // 리셋 : 버튼은 누르면 1 -> 내부 모듈은 active-low 로 사용
    logic rst_n;
    assign rst_n = ~rst;

    // CPU <-> 명령어 ROM
    logic [31:0] instr, instr_addr;

    // CPU <-> APB requester (load / store)
    logic [31:0] addr, wdata, rdata;
    logic rreq, wreq, READY;
    logic [2:0] itype;

    // APB 버스 : 공통 선
    logic [31:0] PADDR, PWDATA;
    logic PENABLE, PWRITE;

    // APB 버스 : 장치별 선 (번호 = PSELx 번호)
    logic [5:0] PSELx;
    logic [5:0] PREADY;
    logic [31:0] PRDATA0, PRDATA1, PRDATA2, PRDATA3, PRDATA4, PRDATA5;

    // 명령어 ROM
    instr_rom U_INSTR_ROM (
        .instr_addr(instr_addr),
        .instr     (instr)
    );

    // CPU (팀 IR 버전)
    rv32i_cpu U_RV32I_CPU (
        .clk  (clk),
        .rst_n(rst_n),
        .*  // instr, instr_addr, addr, wdata, rdata, READY, itype, wreq, rreq
    );

    // APB Master
    //   PREADY 비트 위치 = 장치 번호
    //   { bit5 UART, bit4 FND, bit3 GPIO, bit2 GPI, bit1 GPO, bit0 RAM }
    apb_requester U_APB_REQ (
        .PCLK(clk),
        .PRESETn(rst_n),
        .PADDR(PADDR),
        .PSELx(PSELx),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PREADY({
            PREADY[5], PREADY[4], PREADY[3], PREADY[2], PREADY[1], PREADY[0]
        }),
        .PRDATA0(PRDATA0),
        .PRDATA1(PRDATA1),
        .PRDATA2(PRDATA2),
        .PRDATA3(PRDATA3),
        .PRDATA4(PRDATA4),
        .PRDATA5(PRDATA5),
        .addr(addr),
        .wdata(wdata),
        .wreq(wreq),
        .rreq(rreq),
        .READY(READY),
        .rdata(rdata)
    );

    // PSELx[0] : RAM
    apb_data_mem U_APB_DATA_MEM (
        .PCLK   (clk),
        .PADDR  (PADDR[23:0]),
        .PWDATA (PWDATA),
        .PWRITE (PWRITE),
        .itype  (itype),
        .PSEL   (PSELx[0]),
        .PENABLE(PENABLE),
        .PRDATA (PRDATA0),
        .PREADY (PREADY[0])
    );

    // PSELx[1] : GPO (LD0 ~ LD7)
    apb_gpo U_APB_GPO (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PSEL   (PSELx[1]),
        .PREADY (PREADY[1]),
        .PRDATA (PRDATA1),
        .*  // PADDR, PWDATA, PWRITE, PENABLE, GPO
    );

    // PSELx[2] : GPI (SW0 ~ SW7)
    apb_gpi U_APB_GPI (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PSEL   (PSELx[2]),
        .PREADY (PREADY[2]),
        .PRDATA (PRDATA2),
        .*  // PADDR, PWDATA, PWRITE, PENABLE, GPI
    );

    // PSELx[3] : GPIO (내 담당)
    apb_gpio U_APB_GPIO (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PSEL   (PSELx[3]),
        .PREADY (PREADY[3]),
        .PRDATA (PRDATA3),
        .*  // PADDR, PWDATA, PWRITE, PENABLE, GPIO
    );

    // PSELx[4] : FND (팀원)
    fnd_controller U_FND_CONTROLLER (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PSEL   (PSELx[4]),
        .PREADY (PREADY[4]),
        .PRDATA (PRDATA4),
        .*  // PADDR, PWDATA, PWRITE, PENABLE, fnd_com, dp, fnd_font
    );

    // PSELx[5] : UART (팀원)
    apb_uart U_APB_UART (
        .PCLK   (clk),
        .PRESETn(rst_n),      // 내부에서 rst = ~PRESETn 으로 변환
        .PSEL   (PSELx[5]),
        .PREADY (PREADY[5]),
        .PRDATA (PRDATA5),
        .*  // PADDR, PWDATA, PWRITE, PENABLE, tx, rx
    );

endmodule
