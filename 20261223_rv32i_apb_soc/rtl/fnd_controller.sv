`timescale 1ns / 1ps

module fnd_controller #(
    parameter DIV   = 125_000,  // 10 at tb
    parameter SCANS = 200       // 4 at tb
)(
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    output logic        PREADY,
    output logic [31:0] PRDATA,
    output logic [ 3:0] fnd_com,
    output logic        dp,
    output logic [ 6:0] fnd_font
);

    logic [7:0] w_mux_out;
    logic [1:0] w_ds_sel;
    logic [31:0] ascii;
    logic [5:0] dp_control;
    logic w_blink;

    assign PREADY = PSEL & PENABLE;

    reg_file U_REG_FILE (
        .*,
        .ascii(ascii),
        .dp_control(dp_control)
    );

    dp_control_unit U_DP_CONTROL (
        .control(dp_control),
        .ds_sel(w_ds_sel),
        .blink(w_blink),
        .dp(dp)
    );

    fnd_timebase #(
        .DIV  (DIV),
        .SCANS(SCANS)
    ) U_FND_TIMEBASE (
        .clk(PCLK),
        .rst_n(PRESETn),
        .blink(w_blink),
        .ds_sel(w_ds_sel)
    );

    decoder_2x4 U_DECODER_2x4 (
        .ds_sel (w_ds_sel),
        .fnd_com(fnd_com)
    );


    mux_4x1 U_MUX_4x1 (
        .sel    (w_ds_sel),
        .in     (ascii),
        .mux_out(w_mux_out)
    );

    ascii_BCD U_BCD (
        .ascii(w_mux_out),
        .fnd_font(fnd_font)
    );
endmodule

module reg_file (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    output logic [31:0] ascii,
    output logic [ 5:0] dp_control,
    output logic [31:0] PRDATA
);
    logic [31:0] w_DDR, w_ODR;

    assign dp_control = {w_DDR[31], w_DDR[6:2]};

    fnd_DDR U_REG_DDR (
        .*,
        .DDR(w_DDR)
    );

    fnd_ODR U_REG_ODR (
        .*,
        .disp_off(w_DDR[31]),
        .odr_addr(w_DDR[1:0]),
        .ascii   (ascii),
        .PRDATA (w_ODR)
    );

    always_comb begin
        PRDATA = 32'd0;
        if (PSEL & PENABLE) begin
            case (PADDR[11:0])
                12'h000: PRDATA = w_DDR;
                12'h004, 12'h008, 12'h00c, 12'h010: PRDATA = w_ODR;
            endcase
        end
    end

endmodule

module fnd_DDR (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    output logic [31:0] DDR
);
    // DDR [1:0] : ODR 인덱스 0~3
    // DDR [5:2] : DP 점등 위치 
    // DDR [6]   : DP 깜빢임 설정(1 = 깜빡임)

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            DDR <= 32'b0;
        end else begin
            if (PSEL & PENABLE) begin
                if (PWRITE) begin
                    case (PADDR[11:0])
                        12'h000: DDR <= PWDATA;
                    endcase
                end
            end
        end
    end
endmodule

module fnd_ODR (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PENABLE,
    input  logic        PSEL,
    input  logic        disp_off,
    input  logic [ 1:0] odr_addr,
    output logic [31:0] ascii,
    output logic [31:0] PRDATA
);

    logic [7:0] odr_mem[0:15];

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            odr_mem <= '{default: 8'b0};
        end else begin
            if (PSEL & PENABLE) begin
                if (PWRITE) begin
                    case (PADDR[11:0])
                        12'h004: begin
                            odr_mem[0] <= PWDATA[7:0];
                            odr_mem[1] <= PWDATA[15:8];
                            odr_mem[2] <= PWDATA[23:16];
                            odr_mem[3] <= PWDATA[31:24];
                        end
                        12'h008: begin
                            odr_mem[4] <= PWDATA[7:0];
                            odr_mem[5] <= PWDATA[15:8];
                            odr_mem[6] <= PWDATA[23:16];
                            odr_mem[7] <= PWDATA[31:24];
                        end
                        12'h00c: begin
                            odr_mem[8]  <= PWDATA[7:0];
                            odr_mem[9]  <= PWDATA[15:8];
                            odr_mem[10] <= PWDATA[23:16];
                            odr_mem[11] <= PWDATA[31:24];
                        end
                        12'h010: begin
                            odr_mem[12] <= PWDATA[7:0];
                            odr_mem[13] <= PWDATA[15:8];
                            odr_mem[14] <= PWDATA[23:16];
                            odr_mem[15] <= PWDATA[31:24];
                        end
                    endcase
                end
            end
        end
    end

    always_comb begin
        ascii  = 32'd0;
        PRDATA = 32'd0;
        if (!disp_off) begin
            case (odr_addr)
                2'd0: begin
                    ascii[7:0]   = odr_mem[0];
                    ascii[15:8]  = odr_mem[1];
                    ascii[23:16] = odr_mem[2];
                    ascii[31:24] = odr_mem[3];
                end
                2'd1: begin
                    ascii[7:0]   = odr_mem[4];
                    ascii[15:8]  = odr_mem[5];
                    ascii[23:16] = odr_mem[6];
                    ascii[31:24] = odr_mem[7];
                end
                2'd2: begin
                    ascii[7:0]   = odr_mem[8];
                    ascii[15:8]  = odr_mem[9];
                    ascii[23:16] = odr_mem[10];
                    ascii[31:24] = odr_mem[11];
                end
                2'd3: begin
                    ascii[7:0]   = odr_mem[12];
                    ascii[15:8]  = odr_mem[13];
                    ascii[23:16] = odr_mem[14];
                    ascii[31:24] = odr_mem[15];
                end
            endcase
        end

        case (PADDR[11:0])
            12'h004: begin
                PRDATA[7:0]   = odr_mem[0];
                PRDATA[15:8]  = odr_mem[1];
                PRDATA[23:16] = odr_mem[2];
                PRDATA[31:24] = odr_mem[3];
            end
            12'h008: begin
                PRDATA[7:0]   = odr_mem[4];
                PRDATA[15:8]  = odr_mem[5];
                PRDATA[23:16] = odr_mem[6];
                PRDATA[31:24] = odr_mem[7];
            end
            12'h00c: begin
                PRDATA[7:0]   = odr_mem[8];
                PRDATA[15:8]  = odr_mem[9];
                PRDATA[23:16] = odr_mem[10];
                PRDATA[31:24] = odr_mem[11];
            end
            12'h010: begin
                PRDATA[7:0]   = odr_mem[12];
                PRDATA[15:8]  = odr_mem[13];
                PRDATA[23:16] = odr_mem[14];
                PRDATA[31:24] = odr_mem[15];
            end
        endcase
    end
endmodule

module dp_control_unit (
    input  logic [5:0] control,
    input  logic [1:0] ds_sel,
    input  logic       blink,
    output logic       dp
);
    always_comb begin
        dp = 1'b1;
        if (!control[5]) begin
            if (control[4]) begin
                if (blink) begin
                    dp = ~control[ds_sel];
                end
            end else begin
                dp = ~control[ds_sel];
            end
        end
    end

endmodule

module fnd_timebase #(
    parameter DIV   = 125_000,  // 10 at tb
    parameter SCANS = 200       // 4 at tb
) (
    input logic clk,
    input logic rst_n,
    output logic blink,
    output logic [1:0] ds_sel
);

    logic [  $clog2(DIV)-1:0] counter_reg;
    logic [$clog2(SCANS)-1:0] ds_sel_reg;
    assign ds_sel = ds_sel_reg[1:0];

    always_ff @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            counter_reg <= '0;
            ds_sel_reg <= '0;
            blink <= 1'b0;
        end else begin
            counter_reg <= counter_reg + 1;
            if (counter_reg == (DIV - 1)) begin
                counter_reg <= 0;
                ds_sel_reg  <= ds_sel_reg + 1;
                if (ds_sel_reg == SCANS - 1) begin
                    blink <= ~blink;
                    ds_sel_reg <= 0;
                end
            end
        end
    end


endmodule

module decoder_2x4 (
    input  logic [1:0] ds_sel,
    output logic [3:0] fnd_com
);

    always_comb begin
        case (ds_sel)
            2'b00:   fnd_com = 4'b1110;
            2'b01:   fnd_com = 4'b1101;
            2'b10:   fnd_com = 4'b1011;
            2'b11:   fnd_com = 4'b0111;
            default: fnd_com = 4'b1111;
        endcase
    end

endmodule

module mux_4x1 (
    input  logic [ 1:0] sel,
    input  logic [31:0] in,
    output logic [ 7:0] mux_out
);

    always_comb begin
        case (sel)
            2'b00: mux_out = in[7:0];
            2'b01: mux_out = in[15:8];
            2'b10: mux_out = in[23:16];
            2'b11: mux_out = in[31:24];
        endcase
    end

endmodule


module ascii_BCD (
    input logic [7:0] ascii,
    output logic [6:0] fnd_font   // always 구문에 출력으로 사용할 수 있도록 reg타입으로 선언
);

    always_comb begin
        fnd_font = 7'h7f;
        case (ascii)
            8'h30:        fnd_font = 7'h40;  // 0
            8'h31:        fnd_font = 7'h79;  // 1
            8'h32:        fnd_font = 7'h24;  // 2
            8'h33:        fnd_font = 7'h30;  // 3
            8'h34:        fnd_font = 7'h19;  // 4
            8'h35:        fnd_font = 7'h12;  // 5
            8'h36:        fnd_font = 7'h02;  // 6
            8'h37:        fnd_font = 7'h78;  // 7
            8'h38:        fnd_font = 7'h00;  // 8
            8'h39:        fnd_font = 7'h10;  // 9
            8'h41, 8'h61: fnd_font = 7'h08;  // A
            8'h42, 8'h62: fnd_font = 7'h03;  // b
            8'h43, 8'h63: fnd_font = 7'h46;  // C
            8'h44, 8'h64: fnd_font = 7'h21;  // d
            8'h45, 8'h65: fnd_font = 7'h06;  // E
            8'h46, 8'h66: fnd_font = 7'h0e;  // F
            8'h20:        fnd_font = 7'h77;  // '_' (밑줄)
            8'h2d:        fnd_font = 7'h3f;  // '-'
            8'h48, 8'h68: fnd_font = 7'h09;  // H
            8'h4c, 8'h6c: fnd_font = 7'h47;  // L
            8'h50, 8'h70: fnd_font = 7'h0c;  // P
            8'h55, 8'h75: fnd_font = 7'h41;  // U
        endcase
    end

endmodule
