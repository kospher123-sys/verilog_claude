`timescale 1ns / 1ps
module data_mem #(
    parameter DEPTH = 256
) (
    input  logic        clk,
    input  logic        dwe,
    input  logic [ 2:0] itype,
    input  logic [31:0] daddr,
    input  logic [31:0] dwdata,
    output logic [31:0] drdata
);

    logic [7:0] data_memory[0:255];

    data_sram U_DATA_SRAM (
        .clk(),
        .dwe(),
        .itype(),
        .daddr(),
        .dwdata(),
        .drdata()
    );

    always_ff @(posedge clk) begin
        if (dwe) begin
            case (itype)
                3'b000: begin  //SB
                    data_memory[daddr] <= dwdata[7:0];
                end
                3'b001: begin  //SH
                    data_memory[daddr+1] <= dwdata[15:8];
                    data_memory[daddr]   <= dwdata[7:0];
                end
                3'b010: begin  //SW
                    data_memory[daddr+3] <= dwdata[31:24];
                    data_memory[daddr+2] <= dwdata[23:16];
                    data_memory[daddr+1] <= dwdata[15:8];
                    data_memory[daddr]   <= dwdata[7:0];
                end
            endcase
        end
    end


    always_comb begin
        drdata = 32'd0;
        case (itype)
            3'b000: begin
                drdata = {{24{1'b0}}, data_memory[daddr]};
            end
            3'b001: begin
                drdata = {{16{1'b0}}, data_memory[daddr+1], data_memory[daddr]};
            end
            3'b010: begin
                drdata = {
                    data_memory[daddr+3],
                    data_memory[daddr+2],
                    data_memory[daddr+1],
                    data_memory[daddr]
                };
            end
            3'b100: begin
                drdata = {{24{data_memory[daddr][7]}}, data_memory[daddr]};
            end
            3'b101: begin
                drdata = {
                    {16{data_memory[daddr][7]}},
                    data_memory[daddr+1],
                    data_memory[daddr]
                };
            end
        endcase
    end
endmodule
//           
module data_sram #(
    parameter DEPTH = 256
) (
    input  logic        clk,
    input  logic        dwe,
    input  logic [ 2:0] itype,
    input  logic [31:0] daddr,
    input  logic [31:0] dwdata,
    output logic [31:0] drdata
);
    logic [7:0] data_memory[0:255];

endmodule
