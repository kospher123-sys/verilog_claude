module apb_gpi (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic [ 7:0] GPI,
    output logic        PREADY,
    output logic [31:0] PRDATA
);

    logic [7:0] ddr;
    logic [7:0] idr;
    logic [7:0] gpi_sync0, gpi_sync1;
    assign PREADY = PSEL & PENABLE;

    genvar i;
    generate
        for(i=0; i<8; i=i+1)
            assign gpi_sync0[i] = (ddr[i]) ? GPI[i] : 1'b0;
    endgenerate

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if(!PRESETn) begin
            idr <= 8'h00;
            gpi_sync1 <= 8'h00;
        end else begin
            gpi_sync1 <= gpi_sync0;
            idr <= gpi_sync1;
        end
    end

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            ddr <= 8'd0;
        end else begin
            if (PSEL & PENABLE) begin
                if (PWRITE) begin
                    case (PADDR[11:0])
                        12'h000: ddr <= PWDATA[7:0];
                    endcase
                end
            end
        end
    end

    always_comb begin
        PRDATA = 32'd0;
        case (PADDR[11:0])
            12'h000: PRDATA = {24'd0, ddr};
            12'h004: PRDATA = {24'd0, idr&ddr};
        endcase
    end
endmodule

