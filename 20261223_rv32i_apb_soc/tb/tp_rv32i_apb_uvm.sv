`timescale 1ns / 1ps

interface rc32i_apb_interface (
    input PCLK
);
    logic PRESETn;
    logic PWRITE;
    logic PENABLE;
    logic PSEL;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;
    logic PREADY;
    logic [31:0] PRDATA;
    logic [3:0] fnd_com;
    logic dp;
    logic [6:0] fnd_font;
endinterface

module tp_rv32i_apb_uvm ();

    logic        PCLK;
    logic        PRESETn;
    logic        PWRITE;
    logic        PENABLE;
    logic        PSEL;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;
    logic        PREADY;
    logic [31:0] PRDATA;
    logic [ 3:0] fnd_com;
    logic        dp;
    logic [ 6:0] fnd_font;

    fnd_controller DUT (.*);

    always #5 PCLK = ~PCLK;

    initial begin
        PCLK = 0;
        PRESETn = 0;
        #10;
        PRESETn = 1;
    end
endmodule
