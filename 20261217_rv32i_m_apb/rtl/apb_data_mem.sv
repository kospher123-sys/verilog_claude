`timescale 1ns / 1ps
module apb_data_mem #(
    parameter DEPTH   = 256,
    parameter A_WIDTH = $clog2(DEPTH) - 1
) (
    input  logic             PCLK,
    input  logic [      2:0] itype,
    // APB REQUSETER
    input  logic [A_WIDTH:0] PADDR,    // from requester
    input  logic             PSEL,     // from requester
    input  logic             PENABLE,
    input  logic             PWRITE,
    input  logic [     31:0] PWDATA,
    output logic             PREADY,
    output logic [     31:0] PRDATA
);

    logic [7:0] data_memory[0:DEPTH-1];

    assign PREADY = (PSEL & PENABLE) ? 1'b1 : 1'b0;


    always_ff @(posedge PCLK) begin
        if (PWRITE & PREADY) begin
            case (itype)
                3'b000: begin  //SB
                    data_memory[PADDR] <= PWDATA[7:0];
                end
                3'b001: begin  //SH
                    data_memory[PADDR+1] <= PWDATA[15:8];
                    data_memory[PADDR]   <= PWDATA[7:0];
                end
                3'b010: begin  //SW
                    data_memory[PADDR+3] <= PWDATA[31:24];
                    data_memory[PADDR+2] <= PWDATA[23:16];
                    data_memory[PADDR+1] <= PWDATA[15:8];
                    data_memory[PADDR]   <= PWDATA[7:0];
                end
            endcase
        end
    end


    always_comb begin
        PRDATA = 32'd0;
        case (itype)
            3'b000: begin
                PRDATA = {{24{data_memory[PADDR][7]}}, data_memory[PADDR]};
            end
            3'b001: begin
                PRDATA = {
                    {16{data_memory[PADDR+1][7]}},
                    data_memory[PADDR+1],
                    data_memory[PADDR]
                };
            end
            3'b010: begin
                PRDATA = {
                    data_memory[PADDR+3],
                    data_memory[PADDR+2],
                    data_memory[PADDR+1],
                    data_memory[PADDR]
                };
            end
            3'b100: begin
                PRDATA = {{24{1'b0}}, data_memory[PADDR]};
            end
            3'b101: begin
                PRDATA = {{16{1'b0}}, data_memory[PADDR+1], data_memory[PADDR]};
            end
        endcase
    end
endmodule
