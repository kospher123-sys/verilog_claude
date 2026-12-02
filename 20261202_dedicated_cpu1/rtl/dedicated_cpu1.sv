

module dedicated_cpu1(
        input         clk,
        input         rst,
        output [31:0] out
);

        logic asrc_sel,aload,out_sel,lt,sumsrc_sel,sumload,alusrc_sel;

        control_unit U_CONTROL_UNIT(.*);
        data_path    U_DATA_PATH   (.*);

endmodule


module control_unit(
        input   logic         clk,
        input   logic         rst,
        input   logic         lt,
        output  logic         asrc_sel,
        output  logic         sumsrc_sel,
        output  logic         alusrc_sel,
        output  logic         aload,
        output  logic         sumload,
        output  logic         out_sel
);
        typedef enum logic [2:0] {S1, S2, S3, S4, S5} state_e;
        state_e c_state, n_state;

        always_ff@(posedge clk, posedge rst) begin
                if(rst) begin
                        c_state    <= S1;
                end else begin
                        c_state <= n_state;
                end
        end
        

        always_comb begin
                n_state    = c_state;
                asrc_sel   = 0;
                aload      = 0;
                sumsrc_sel = 0;
                sumload    = 0;
                alusrc_sel = 0;
                out_sel    = 0;

                case (c_state)
                        S1: begin               // int a = 0
                                asrc_sel   = 1'b0;
                                aload      = 1'b1;
                                sumsrc_sel = 1'b0;
                                sumload    = 1'b1;
                                alusrc_sel = 1'b0;
                                out_sel    = 1'b0;
                                n_state    = S2;
                        end
                        S2: begin               //while(a<10)
                                asrc_sel   = 1'b0;
                                aload      = 1'b0;
                                sumsrc_sel = 1'b0;
                                sumload    = 1'b0;
                                alusrc_sel = 1'b0;
                                out_sel    = 1'b0;
                                if (!lt) begin
                                        n_state  = S5;
                                end else begin
                                        n_state  = S3;
                                end
                        end
                        S3: begin               // a = a +1
                                asrc_sel   = 1'b1;
                                aload      = 1'b1;
                                sumsrc_sel = 1'b0;
                                sumload    = 1'b0;
                                alusrc_sel = 1'b0;
                                out_sel    = 1'b0;
                                n_state    = S4;
                        end
                        S4: begin               // sum = sum + a
                                asrc_sel   = 1'b0;
                                aload      = 1'b0;
                                sumsrc_sel = 1'b1;
                                sumload    = 1'b1;
                                alusrc_sel = 1'b1;
                                out_sel    = 1'b0;
                                n_state    = S2;
                        end
                        S5: begin               // out = a
                                asrc_sel   = 1'b0;
                                aload      = 1'b0;
                                sumsrc_sel = 1'b0;
                                sumload    = 1'b0;
                                alusrc_sel = 1'b0;
                                out_sel    = 1'b1;
                                n_state    = S5;
                        end
                endcase
        end
endmodule


module data_path(
        input  logic         clk,
        input  logic         rst,
				// register A
        input  logic         asrc_sel,
        input  logic         aload,
				// register SUM
        input  logic         sumsrc_sel,
        input  logic         sumload,
				// ALU
        input  logic         alusrc_sel,
				// OUT
        input  logic         out_sel,
        output logic         lt,
        output logic  [31:0] out
);

        logic [31:0] alu_result,asrc_mux, areg_q,alusrc_mux,alusrc_sel;
				logic [31:0] sumsrc_mux,sumreg_q;

        assign out = (out_sel) ? sumreg_q: 32'hz;


        mux_2x1 U_ASRC_MUX(
                .*,
								.src_sel(asrc_sel),
                .in0       (32'd0),
                .in1       (alu_result),
                .mux_out   (asrc_mux)
        );
        
        register U_REG_A(
								.*,
                .load(aload),
                .d         (asrc_mux),
                .q         (areg_q)
        );
        
        mux_2x1 U_SUMSRC_MUX(
                .*,
                .src_sel(sumsrc_sel),
                .in0       (32'd0),
                .in1       (alu_result),
                .mux_out   (sumsrc_mux)
        );
        
        register U_REG_SUM(
                .*,
                .load(sumload),
                .d         (sumsrc_mux),
                .q         (sumreg_q)
        );
        
        lt_comp U_LT_COMP(
                .a(areg_q),
                .b(32'd10),
                .lt(lt)
        );
        
        mux_2x1 U_ALUSRC_MUX(
                .*,
                .src_sel(alusrc_sel),
                .in0       (32'b1),
                .in1       (sumreg_q),
                .mux_out   (alusrc_mux)
        );
        
        alu U_ALU(
                .a         (areg_q),
                .b         (alusrc_mux),
                .alu_result(alu_result)
        );


endmodule

module lt_comp(
        input  logic [31:0] a,
        input  logic [31:0] b,
        output logic                    lt
);

        assign lt = (a<b);

endmodule

module mux_2x1(
        input  logic         src_sel,
        input  logic  [31:0] in0,
        input  logic  [31:0] in1,
        output logic  [31:0] mux_out
);
        
        always_comb begin
                case (src_sel) 
                        1'b0 : mux_out = in0;
                        1'b1 : mux_out = in1;
                        default: mux_out = in0;
                endcase
                
        end
endmodule

module register(
        input  logic        clk,
        input  logic        rst,
        input  logic        load,
        input  logic [31:0] d,
        output logic [31:0] q
);

        always_ff @(posedge clk, posedge rst)  begin
                if (rst) begin
                        q <= 32'b0;
                end else begin
                        if (load) q <= d;
                end
        end
endmodule

module alu(
        input  logic [31:0] a,
        input  logic [31:0] b,
        output logic [31:0] alu_result
);

        assign alu_result = a +b;
endmodule
