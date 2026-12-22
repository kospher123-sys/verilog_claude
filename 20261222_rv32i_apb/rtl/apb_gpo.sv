module apb_gpo (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PSEL,
    input  logic        PENABLE,
    output logic [ 7:0] GPO,
    output logic        PREADY,
    output logic [31:0] PRDATA
);

    localparam logic [7:0] ADDR_DDR = 12'h000, ADDR_ODR = 12'h004;

    logic [7:0] ddr;
    logic [7:0] odr;
    // reponse
    assign PREADY = PSEL & PENABLE;

    genvar i;
    generate
        for(i=0; i<8; i=i+1)
            assign GPO[i] = (ddr[i]) ? odr[i] : 1'bz;
    endgenerate

    // write SL
    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            ddr <= 8'd0;
            odr <= 8'd0;
        end else begin
            if (PSEL & PENABLE) begin
                if (PWRITE) begin
                    case (PADDR[11:0])
                        ADDR_DDR: ddr <= PWDATA[7:0];
                        ADDR_ODR: odr <= PWDATA[7:0];
                    endcase
                end
            end
        end
    end

    always_comb begin
        PRDATA = 32'd0;
        case (PADDR[11:0])
            ADDR_DDR: PRDATA = {24'd0, ddr};
            ADDR_ODR: PRDATA = {24'd0, odr};
        endcase
    end
endmodule

