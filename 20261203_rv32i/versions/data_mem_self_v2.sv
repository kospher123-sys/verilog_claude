`timescale 1ns / 1ps
import rv32i_pkg::*;
module data_mem (
    input logic clk, input logic dwe, input logic [2:0] itype,
    input logic [31:0] daddr, input logic [31:0] dwdata, output logic [31:0] drdata);
    logic [31:0] data_memory[0:64];
    always_ff @(posedge clk) begin
        if (dwe) begin
            case (itype)
                SB: begin
                    data_memory[daddr]   = {24'b0,dwdata[7:0]};
                    data_memory[daddr+1] = {24'b0,dwdata[15:8]};
                    data_memory[daddr+2] = {24'b0,dwdata[23:16]};
                    data_memory[daddr+3] = {24'b0,dwdata[31:24]};
                end
                SH: begin
                    data_memory[daddr]   = {16'b0,dwdata[15:0]};
                    data_memory[daddr+1] = {16'b0,dwdata[31:16]};
                end
                SW: begin data_memory[daddr] = dwdata; end
            endcase
        end
    end
    always_comb begin
        drdata = 0;
        case (itype)
            SB: drdata = {data_memory[daddr+3][7:0],data_memory[daddr+2][7:0],data_memory[daddr+1][7:0],data_memory[daddr][7:0]};
            SH: drdata = {data_memory[daddr+1][15:0], data_memory[daddr][15:0]};
            SW: drdata = data_memory[daddr];
        endcase
    end
endmodule
