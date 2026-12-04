`timescale 1ns / 1ps
import rv32i_pkg::*;
module data_mem (
    input logic clk, input logic dwe, input logic [2:0] itype,
    input logic [31:0] daddr, input logic [31:0] dwdata, output logic [31:0] drdata);
    logic [31:0] data_memory_w[0:64];
    logic [15:0] data_memory_h[0:64];
    logic [ 7:0] data_memory_b[0:64];
    always_ff @(posedge clk) begin
        if (dwe) begin
            case (itype)
                SB: begin
                    data_memory_b[daddr]   = dwdata[7:0];
                    data_memory_b[daddr+1] = dwdata[15:8];
                    data_memory_b[daddr+2] = dwdata[23:16];
                    data_memory_b[daddr+3] = dwdata[31:24];
                end
                SH: begin
                    data_memory_h[daddr]   = dwdata[15:0];
                    data_memory_h[daddr+1] = dwdata[31:16];
                end
                SW: begin data_memory_w[daddr] = dwdata; end
            endcase
        end
    end
    always_comb begin
        case (itype)
            SB: drdata = {data_memory_b[daddr+3],data_memory_b[daddr+2],data_memory_b[daddr+1],data_memory_b[daddr]};
            SH: drdata = {data_memory_h[daddr+1], data_memory_h[daddr]};
            SW: drdata = data_memory_w[daddr];
        endcase
    end
endmodule
