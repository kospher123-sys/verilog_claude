`timescale 1ns / 1ps
// ============================================================
//  APB Requester (Master)
//  - CPU 의 load / store 요청을 APB 신호(SETUP -> ACCESS)로 바꿔 줌
//  - 수업 원본 구조(FSM + addr_dec + mux_8x1) 유지, [FIX] 표시 부분만 수정
// ============================================================
module apb_requester (
    input  logic        PCLK,
    input  logic        PRESETn,

    // APB 버스 쪽
    output logic [31:0] PADDR,     // 주소
    output logic [ 5:0] PSELx,     // 장치 선택 (0:RAM 1:GPO 2:GPI 3:GPIO 4:FND 5:UART)
    output logic        PENABLE,   // ACCESS 단계 표시
    output logic        PWRITE,    // 1 : 쓰기, 0 : 읽기
    output logic [31:0] PWDATA,    // 쓸 데이터
    input  logic [ 5:0] PREADY,    // 장치별 응답
    input  logic [31:0] PRDATA0,   // 장치별 읽은 데이터
    input  logic [31:0] PRDATA1,
    input  logic [31:0] PRDATA2,
    input  logic [31:0] PRDATA3,
    input  logic [31:0] PRDATA4,
    input  logic [31:0] PRDATA5,   // [FIX] 콤마 누락 수정

    // CPU 쪽
    input  logic [31:0] addr,      // load / store 주소
    input  logic [31:0] wdata,     // store 데이터
    input  logic        wreq,      // 쓰기 요청 (store)
    input  logic        rreq,      // 읽기 요청 (load)
    output logic        READY,     // 전송 끝 -> CPU
    output logic [31:0] rdata      // 읽은 데이터 -> CPU
);

    // FSM : IDLE -> SETUP -> ACCESS
    typedef enum logic [1:0] {     // [FIX] type -> typedef
        IDLE,
        SETUP,
        ACCESS
    } state_e;

    state_e c_state, n_state;

    logic       transfer;
    logic [5:0] psel_dec;
    logic [2:0] mux_sel;

    // CPU 가 읽기나 쓰기를 요청하면 전송 시작
    assign transfer = wreq | rreq;

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) c_state <= IDLE;
        else          c_state <= n_state;
    end

    // 다음 상태
    always_comb begin
        n_state = c_state;
        case (c_state)
            IDLE  : if (transfer) n_state = SETUP;
            SETUP :               n_state = ACCESS;
            ACCESS: begin
                if (READY) begin             // [FIX] PREADY(6bit) -> 선택된 slave의 READY
                    if (!transfer) n_state = IDLE;
                    else           n_state = SETUP;
                end
            end
            default:              n_state = IDLE;
        endcase
    end

    // [FIX] 전송 시작할 때 주소/데이터/방향 래치 (SETUP~ACCESS 동안 고정)
    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            PADDR  <= 32'd0;
            PWDATA <= 32'd0;
            PWRITE <= 1'b0;
        end else if (transfer && ((c_state == IDLE) || (c_state == ACCESS && READY))) begin
            PADDR  <= addr;
            PWDATA <= wdata;
            PWRITE <= wreq;
        end
    end

    // [FIX] 출력 : PENABLE 은 ACCESS 에서만, PSEL 은 SETUP/ACCESS 에서만
    assign PENABLE = (c_state == ACCESS);
    assign PSELx   = (c_state == IDLE) ? 6'b0 : psel_dec;

    // 주소 디코더 + 응답 MUX
    addr_dec U_ADDR_DEC (
        .addr   (PADDR),     // [FIX] 래치된 주소로 디코딩
        .PSELx  (psel_dec),
        .mux_sel(mux_sel)
    );

    mux_8x1 U_MUX_8x1 (
        .sel    (mux_sel),
        // PRDATA : 선택된 장치 것만 통과
        .in0    (PRDATA0),   // 장치들의 PRDATA
        .in1    (PRDATA1),
        .in2    (PRDATA2),
        .in3    (PRDATA3),
        .in4    (PRDATA4),
        .in5    (PRDATA5),
        .in6    (32'd0),
        .in7    (32'd0),
        .mux_out(rdata),     // -> CPU
        // PREADY : 선택된 장치 것만 통과
        .PREADY ({2'b0, PREADY}),
        .READY  (READY)      // -> CPU
    );

endmodule


// ------------------------------------------------------------
// 주소 디코더 : 주소를 보고 PSEL 하나만 1 로 켬
//   0x1xxx_xxxx -> RAM,  0x2000_Nxxx -> 주변장치 N
// ------------------------------------------------------------
module addr_dec (
    input  logic [31:0] addr,
    output logic [ 5:0] PSELx,
    output logic [ 2:0] mux_sel
);
    always_comb begin
        PSELx   = 6'b000000;
        mux_sel = 3'b000;
        case (addr[31:28])
            4'b0001: begin                       // RAM
                PSELx[0] = 1'b1;
                mux_sel  = 3'b000;
            end
            4'b0010: begin                       // 주변장치 : A15~12 로 구분
                case (addr[15:12])
                    4'b0000: begin PSELx[1] = 1'b1; mux_sel = 3'b001; end  // GPO
                    4'b0001: begin PSELx[2] = 1'b1; mux_sel = 3'b010; end  // GPI
                    4'b0010: begin PSELx[3] = 1'b1; mux_sel = 3'b011; end  // GPIO
                    4'b0011: begin PSELx[4] = 1'b1; mux_sel = 3'b100; end  // FND
                    4'b0100: begin PSELx[5] = 1'b1; mux_sel = 3'b101; end  // UART
                    default: ;
                endcase
            end
            default: ;
        endcase
    end
endmodule


// ------------------------------------------------------------
// 응답 MUX : 선택된 장치의 PRDATA / PREADY 를 CPU 로 전달
// ------------------------------------------------------------
module mux_8x1 (
    input  logic [ 2:0] sel,
    // PRDATA : 선택된 장치 것만 통과
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [31:0] in3,
    input  logic [31:0] in4,
    input  logic [31:0] in5,
    input  logic [31:0] in6,
    input  logic [31:0] in7,
    output logic [31:0] mux_out,   // -> CPU
    // PREADY : 선택된 장치 것만 통과
    input  logic [ 7:0] PREADY,
    output logic        READY      // -> CPU
);
    always_comb begin
        case (sel)
            3'b000:  begin mux_out = in0; READY = PREADY[0]; end
            3'b001:  begin mux_out = in1; READY = PREADY[1]; end
            3'b010:  begin mux_out = in2; READY = PREADY[2]; end
            3'b011:  begin mux_out = in3; READY = PREADY[3]; end
            3'b100:  begin mux_out = in4; READY = PREADY[4]; end
            3'b101:  begin mux_out = in5; READY = PREADY[5]; end
            3'b110:  begin mux_out = in6; READY = PREADY[6]; end
            default: begin mux_out = in7; READY = PREADY[7]; end
        endcase
    end
endmodule
