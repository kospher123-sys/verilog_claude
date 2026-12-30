`timescale 1ns / 1ps

// APB UART (0x2000_4000, PSELx[5])
//   0x00 STATUS  (R): {rx_full, rx_empty, tx_full, tx_empty}
//   0x04 TX_DATA (W): TX FIFO push
//   0x08 RX_DATA (R): RX FIFO pop
module apb_uart #(
    parameter int CLK_FREQ   = 100_000_000,
    parameter int BAUD_RATE  = 9600,
    parameter int FIFO_DEPTH = 16
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PWDATA,
    output logic        PREADY,
    output logic [31:0] PRDATA,
    output logic        tx,
    input  logic        rx
);

    localparam logic [7:0] ASTATUS  = 8'h00;
    localparam logic [7:0] ATX_DATA = 8'h04;
    localparam logic [7:0] ARX_DATA = 8'h08;
    localparam int         F_COUNT  = CLK_FREQ / (BAUD_RATE * 16);

    logic rst;
    assign rst = ~PRESETn;

    logic       w_b_tick;
    logic       w_tx_busy;
    logic [7:0] w_tx_pop_data;
    logic       w_tx_full, w_tx_empty;
    logic [7:0] w_rx_data, w_rx_pop_data;
    logic       w_rx_done;
    logic       w_rx_full, w_rx_empty;

    // 2-FF sync for async rx input
    logic rx_sync_ff1, rx_sync_ff2;

    always_ff @(posedge PCLK, posedge rst) begin
        if (rst) begin
            rx_sync_ff1 <= 1'b1;
            rx_sync_ff2 <= 1'b1;
        end else begin
            rx_sync_ff1 <= rx;
            rx_sync_ff2 <= rx_sync_ff1;
        end
    end

    assign PREADY = PENABLE & PSEL;

    logic tx_push, tx_pop, rx_pop;
    assign tx_push = PREADY & PWRITE  & (PADDR[7:0] == ATX_DATA);
    assign tx_pop  = ~w_tx_busy & ~w_tx_empty;
    assign rx_pop  = PREADY & !PWRITE & (PADDR[7:0] == ARX_DATA);

    assign PRDATA = (PADDR[7:0] == ASTATUS)  ? {28'd0, w_rx_full, w_rx_empty, w_tx_full, w_tx_empty} :
                    (PADDR[7:0] == ARX_DATA) ? {24'h00_0000, w_rx_pop_data} :
                                               32'h0000_0000;

    baud_tick_gen #(
        .F_COUNT (F_COUNT)
    ) U_TICK_GEN (
        .clk    (PCLK),
        .rst    (rst),
        .b_tick (w_b_tick)
    );

    fifo #(
        .DEPTH       (FIFO_DEPTH),
        .D_BIT_WIDTH (8)
    ) U_FIFO_TX (
        .clk       (PCLK),
        .rst       (rst),
        .push      (tx_push),
        .pop       (tx_pop),
        .push_data (PWDATA[7:0]),
        .pop_data  (w_tx_pop_data),
        .full      (w_tx_full),
        .empty     (w_tx_empty)
    );

    uart_tx U_UART_TX (
        .clk      (PCLK),
        .rst      (rst),
        .tx_start (~w_tx_empty),
        .tx_data  (w_tx_pop_data),
        .b_tick   (w_b_tick),
        .tx       (tx),
        .tx_busy  (w_tx_busy)
    );

    uart_rx U_UART_RX (
        .clk     (PCLK),
        .rst     (rst),
        .rx      (rx_sync_ff2),
        .b_tick  (w_b_tick),
        .rx_data (w_rx_data),
        .rx_done (w_rx_done)
    );

    fifo #(
        .DEPTH       (FIFO_DEPTH),
        .D_BIT_WIDTH (8)
    ) U_FIFO_RX (
        .clk       (PCLK),
        .rst       (rst),
        .push      (w_rx_done),
        .pop       (rx_pop),
        .push_data (w_rx_data),
        .pop_data  (w_rx_pop_data),
        .full      (w_rx_full),
        .empty     (w_rx_empty)
    );

endmodule

module baud_tick_gen #(
    parameter int F_COUNT = 100_000_000 / (9600 * 16)
) (
    input  logic clk,
    input  logic rst,
    output logic b_tick
);

    localparam int CNT_WIDTH = (F_COUNT > 1) ? $clog2(F_COUNT) : 1;
    logic [CNT_WIDTH-1:0] counter_reg;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            counter_reg <= '0;
            b_tick      <= 1'b0;
        end else begin
            if (counter_reg == F_COUNT - 1) begin
                counter_reg <= '0;
                b_tick      <= 1'b1;
            end else begin
                counter_reg <= counter_reg + 1'b1;
                b_tick      <= 1'b0;
            end
        end
    end

endmodule

module uart_tx (
    input  logic       clk,
    input  logic       rst,
    input  logic       tx_start,
    input  logic [7:0] tx_data,
    input  logic       b_tick,
    output logic       tx,
    output logic       tx_busy
);

    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        START = 2'b01,
        DATA  = 2'b10,
        STOP  = 2'b11
    } tx_state_e;

    tx_state_e  c_state, n_state;
    logic [2:0] bit_count_reg, bit_count_next;
    logic [3:0] b_tick_cnt_reg, b_tick_cnt_next;
    logic [7:0] data_reg, data_next;
    logic       tx_reg, tx_next;
    logic       tx_busy_reg, tx_busy_next;

    assign tx      = tx_reg;
    assign tx_busy = tx_busy_reg;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            c_state        <= IDLE;
            bit_count_reg  <= 3'd0;
            b_tick_cnt_reg <= 4'd0;
            data_reg       <= 8'h00;
            tx_reg         <= 1'b1;
            tx_busy_reg    <= 1'b0;
        end else begin
            c_state        <= n_state;
            bit_count_reg  <= bit_count_next;
            b_tick_cnt_reg <= b_tick_cnt_next;
            data_reg       <= data_next;
            tx_reg         <= tx_next;
            tx_busy_reg    <= tx_busy_next;
        end
    end

    always_comb begin
        n_state         = c_state;
        bit_count_next  = bit_count_reg;
        b_tick_cnt_next = b_tick_cnt_reg;
        data_next       = data_reg;
        tx_next         = tx_reg;
        tx_busy_next    = tx_busy_reg;

        case (c_state)
            IDLE : begin
                tx_next      = 1'b1;
                tx_busy_next = 1'b0;
                if (tx_start) begin
                    bit_count_next  = 3'd0;
                    b_tick_cnt_next = 4'd0;
                    data_next       = tx_data;
                    tx_busy_next    = 1'b1;
                    n_state         = START;
                end
            end

            START : begin
                tx_next      = 1'b0;
                tx_busy_next = 1'b1;
                if (b_tick) begin
                    if (b_tick_cnt_reg == 4'd15) begin
                        b_tick_cnt_next = 4'd0;
                        n_state         = DATA;
                    end else begin
                        b_tick_cnt_next = b_tick_cnt_reg + 4'd1;
                    end
                end
            end

            DATA : begin
                tx_next      = data_reg[0];
                tx_busy_next = 1'b1;
                if (b_tick) begin
                    if (b_tick_cnt_reg == 4'd15) begin
                        b_tick_cnt_next = 4'd0;
                        if (bit_count_reg == 3'd7) begin
                            bit_count_next = 3'd0;
                            n_state        = STOP;
                        end else begin
                            data_next      = {1'b0, data_reg[7:1]};
                            bit_count_next = bit_count_reg + 3'd1;
                        end
                    end else begin
                        b_tick_cnt_next = b_tick_cnt_reg + 4'd1;
                    end
                end
            end

            STOP : begin
                tx_next      = 1'b1;
                tx_busy_next = 1'b1;
                if (b_tick) begin
                    if (b_tick_cnt_reg == 4'd15) begin
                        b_tick_cnt_next = 4'd0;
                        tx_busy_next    = 1'b0;
                        n_state         = IDLE;
                    end else begin
                        b_tick_cnt_next = b_tick_cnt_reg + 4'd1;
                    end
                end
            end

            default : begin
                n_state         = IDLE;
                tx_next         = 1'b1;
                tx_busy_next    = 1'b0;
                bit_count_next  = 3'd0;
                b_tick_cnt_next = 4'd0;
                data_next       = 8'h00;
            end
        endcase
    end

endmodule

module uart_rx (
    input  logic       clk,
    input  logic       rst,
    input  logic       rx,
    input  logic       b_tick,
    output logic [7:0] rx_data,
    output logic       rx_done
);

    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        START = 2'b01,
        DATA  = 2'b10,
        STOP  = 2'b11
    } rx_state_e;

    rx_state_e  c_state, n_state;
    logic [3:0] b_tick_cnt, b_tick_cnt_next;
    logic [2:0] bit_cnt, bit_cnt_next;
    logic [7:0] data_reg, data_next;
    logic [7:0] rx_data_reg, rx_data_next;
    logic       rx_done_reg, rx_done_next;

    assign rx_data = rx_data_reg;
    assign rx_done = rx_done_reg;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            c_state     <= IDLE;
            b_tick_cnt  <= 4'd0;
            bit_cnt     <= 3'd0;
            data_reg    <= 8'h00;
            rx_data_reg <= 8'h00;
            rx_done_reg <= 1'b0;
        end else begin
            c_state     <= n_state;
            b_tick_cnt  <= b_tick_cnt_next;
            bit_cnt     <= bit_cnt_next;
            data_reg    <= data_next;
            rx_data_reg <= rx_data_next;
            rx_done_reg <= rx_done_next;
        end
    end

    always_comb begin
        n_state         = c_state;
        b_tick_cnt_next = b_tick_cnt;
        bit_cnt_next    = bit_cnt;
        data_next       = data_reg;
        rx_data_next    = rx_data_reg;
        rx_done_next    = 1'b0;

        case (c_state)
            IDLE : begin
                b_tick_cnt_next = 4'd0;
                if (b_tick && !rx) begin
                    n_state = START;
                end
            end

            START : begin
                if (b_tick) begin
                    if (b_tick_cnt == 4'd7) begin
                        b_tick_cnt_next = 4'd0;
                        if (rx == 1'b0) begin
                            bit_cnt_next = 3'd0;
                            data_next    = 8'h00;
                            n_state      = DATA;
                        end else begin
                            n_state = IDLE;
                        end
                    end else begin
                        b_tick_cnt_next = b_tick_cnt + 4'd1;
                    end
                end
            end

            DATA : begin
                if (b_tick) begin
                    if (b_tick_cnt == 4'd15) begin
                        b_tick_cnt_next = 4'd0;
                        data_next       = {rx, data_reg[7:1]};
                        if (bit_cnt == 3'd7) begin
                            n_state = STOP;
                        end else begin
                            bit_cnt_next = bit_cnt + 3'd1;
                        end
                    end else begin
                        b_tick_cnt_next = b_tick_cnt + 4'd1;
                    end
                end
            end

            STOP : begin
                if (b_tick) begin
                    if (b_tick_cnt == 4'd15) begin
                        n_state         = IDLE;
                        rx_data_next    = data_reg;
                        b_tick_cnt_next = 4'd0;
                        rx_done_next    = 1'b1;
                    end else begin
                        b_tick_cnt_next = b_tick_cnt + 4'd1;
                    end
                end
            end

            default : begin
                n_state         = IDLE;
                b_tick_cnt_next = 4'd0;
                bit_cnt_next    = 3'd0;
                data_next       = 8'h00;
                rx_done_next    = 1'b0;
            end
        endcase
    end

endmodule

module fifo #(
    parameter int DEPTH       = 16,
    parameter int A_BIT_WIDTH = $clog2(DEPTH),
    parameter int D_BIT_WIDTH = 8
) (
    input  logic                     clk,
    input  logic                     rst,
    input  logic                     push,
    input  logic                     pop,
    input  logic [D_BIT_WIDTH - 1:0] push_data,
    output logic [D_BIT_WIDTH - 1:0] pop_data,
    output logic                     full,
    output logic                     empty
);

    logic [A_BIT_WIDTH - 1:0] w_wptr, w_rptr;

    fifo_reg_file #(
        .DEPTH       (DEPTH),
        .A_BIT_WIDTH (A_BIT_WIDTH),
        .D_BIT_WIDTH (D_BIT_WIDTH)
    ) U_FIFO_REG_FILE (
        .clk   (clk),
        .we    (~full & push),
        .wdata (push_data),
        .waddr (w_wptr),
        .raddr (w_rptr),
        .rdata (pop_data)
    );

    fifo_ctrl_unit #(
        .A_BIT_WIDTH (A_BIT_WIDTH)
    ) U_FIFO_CTRL_UNIT (
        .clk   (clk),
        .rst   (rst),
        .push  (push),
        .pop   (pop),
        .wptr  (w_wptr),
        .rptr  (w_rptr),
        .full  (full),
        .empty (empty)
    );

endmodule

module fifo_reg_file #(
    parameter int DEPTH       = 16,
    parameter int A_BIT_WIDTH = $clog2(DEPTH),
    parameter int D_BIT_WIDTH = 8
) (
    input  logic                     clk,
    input  logic                     we,
    input  logic [D_BIT_WIDTH - 1:0] wdata,
    input  logic [A_BIT_WIDTH - 1:0] waddr,
    input  logic [A_BIT_WIDTH - 1:0] raddr,
    output logic [D_BIT_WIDTH - 1:0] rdata
);

    logic [D_BIT_WIDTH - 1:0] mem [0:DEPTH - 1];

    always_ff @(posedge clk) begin
        if (we) begin
            mem[waddr] <= wdata;
        end
    end

    assign rdata = mem[raddr];

endmodule

module fifo_ctrl_unit #(
    parameter int A_BIT_WIDTH = 4
) (
    input  logic                     clk,
    input  logic                     rst,
    input  logic                     push,
    input  logic                     pop,
    output logic [A_BIT_WIDTH - 1:0] wptr,
    output logic [A_BIT_WIDTH - 1:0] rptr,
    output logic                     full,
    output logic                     empty
);

    logic [A_BIT_WIDTH - 1:0] wptr_reg, wptr_next;
    logic [A_BIT_WIDTH - 1:0] rptr_reg, rptr_next;
    logic                     full_reg, full_next;
    logic                     empty_reg, empty_next;

    assign wptr  = wptr_reg;
    assign rptr  = rptr_reg;
    assign full  = full_reg;
    assign empty = empty_reg;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            wptr_reg  <= '0;
            rptr_reg  <= '0;
            full_reg  <= 1'b0;
            empty_reg <= 1'b1;
        end else begin
            wptr_reg  <= wptr_next;
            rptr_reg  <= rptr_next;
            full_reg  <= full_next;
            empty_reg <= empty_next;
        end
    end

    always_comb begin
        wptr_next  = wptr_reg;
        rptr_next  = rptr_reg;
        full_next  = full_reg;
        empty_next = empty_reg;

        case ({push, pop})
            2'b10 : begin
                if (!full_reg) begin
                    empty_next = 1'b0;
                    wptr_next  = wptr_reg + 1'b1;
                    if (wptr_next == rptr_reg) full_next = 1'b1;
                end
            end

            2'b01 : begin
                if (!empty_reg) begin
                    full_next = 1'b0;
                    rptr_next = rptr_reg + 1'b1;
                    if (rptr_next == wptr_reg) empty_next = 1'b1;
                end
            end

            2'b11 : begin
                if (full_reg) begin
                    full_next = 1'b0;
                    rptr_next = rptr_reg + 1'b1;
                end else if (empty_reg) begin
                    empty_next = 1'b0;
                    wptr_next  = wptr_reg + 1'b1;
                end else begin
                    wptr_next = wptr_reg + 1'b1;
                    rptr_next = rptr_reg + 1'b1;
                end
            end

            default : ;
        endcase
    end

endmodule
