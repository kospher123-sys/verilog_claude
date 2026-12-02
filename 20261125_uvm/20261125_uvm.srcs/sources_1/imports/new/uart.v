`timescale 1ns / 1ps

module uart (
    input        clk,
    input        rst,
    input        rx,
    input        tx_start,
    input  [7:0] tx_data,
    output       rx_done,
    output [7:0] rx_data,
    output       tx,
    output       tx_busy
);

    wire w_b_tick, w_rx_done;
    wire [7:0] w_rx_data;

    assign rx_done = w_rx_done;
    assign rx_data = w_rx_data;

    uart_rx U_UART_RX (
        .clk    (clk),
        .rst    (rst),
        .rx     (rx),
        .b_tick (w_b_tick),
        .rx_data(w_rx_data),
        .rx_done(w_rx_done)
    );

    uart_tx_datastate U_UART_TX (
        .clk  (clk),
        .rst   (rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .b_tick  (w_b_tick),
        .tx  (tx),
        .tx_busy (tx_busy)
    );


    baud_tick_gen_datastate U_BAUD_TICK_GEN (
        .clk(clk),
        .rst(rst),
        .b_tick(w_b_tick)
    );



endmodule
