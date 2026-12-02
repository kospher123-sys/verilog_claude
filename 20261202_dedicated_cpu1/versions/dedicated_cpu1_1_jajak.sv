

module dedicated_cpu1_1(
        input         clk,
        input         rst,
        output [31:0] out
);

				logic regsrc_sel, load, lt, out_sel;
				logic [1:0] ra0, ra1, wa;

        control_unit U_CONTROL_UNIT(.*);
        data_path    U_DATA_PATH   (.*);

endmodule


module control_unit(
        input   logic         clk,
        input   logic         rst,
        input   logic         lt,
				output  logic				  regsrc_sel,
				output  logic	        load,
				output  logic	[1:0]   ra0,
				output  logic	[1:0]   ra1,
				output  logic	[1:0]   wa,
        output  logic         out_sel
);
        typedef enum logic [2:0] {S1, S2, S3, S4, S5, S6, S7} state_e;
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
								regsrc_sel = 1'b0;
								load			 = 1'b0;
								ra0        = 2'b0;
								ra1				 = 2'b0;
								wa				 = 2'b0;
                out_sel    = 0;

                case (c_state)
                        S1: begin               // int a = 0
																regsrc_sel = 1'b0;
																load			 = 1'b1;
																ra0        = 2'd0;
																ra1				 = 2'd0;
																wa				 = 2'd1;
                                out_sel    = 1'b0;
                                n_state    = S2;
                        end
                        S2: begin               //while(a<10)
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'd2;
																ra1				 = 2'd0;
																wa				 = 2'd2;
                                out_sel    = 1'b0;
																n_state		 = S3;
                        end
                        S3: begin               //while(a<10)
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'd2;
																ra1				 = 2'd0;
																wa				 = 2'd3;
                                out_sel    = 1'b0;
																n_state		 = S4;
                        end
                        S4: begin               // a = a +1
																regsrc_sel = 1'b0;
																load			 = 1'b0;
																ra0        = 2'd2;
																ra1				 = 2'd0;
																wa				 = 2'd0;
                                out_sel    = 1'b0;
                                if (!lt) begin
                                        n_state  = S7;
                                end else begin
                                        n_state  = S5;
                                end
                        end
                        S5: begin               // sum = sum + a
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'd2;
																ra1				 = 2'd1;
																wa				 = 2'd2;
                                out_sel    = 1'b0;
                                n_state    = S6;
                        end
                        S6: begin               // out = a
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'd2;
																ra1				 = 2'd3;
																wa				 = 2'd3;
                                out_sel    = 1'b0;
                                n_state    = S4;
                        end

                        S7: begin               // out = a
																regsrc_sel = 1'b0;
																load			 = 1'b0;
																ra0        = 2'd0;
																ra1				 = 2'd0;
																wa				 = 2'd0;
                                out_sel    = 1'b1;
                                n_state    = S7;
                        end
                endcase
        end
endmodule


module data_path(
        input  logic         clk,
        input  logic         rst,
				input  logic				 regsrc_sel,
				input  logic	       load,
				input  logic	       out_sel,
				input  logic	[1:0]  ra0,
				input  logic	[1:0]  ra1,
				input  logic	[1:0]  wa,
        output logic         lt,
        output logic  [31:0] out
);

        logic [31:0] alu_result,regsrc_mux;
				logic [1:0] rd0, rd1;

        assign out = (out_sel) ? rd1: 32'hz;


        mux_2x1 U_REGSRC_MUX(
								.src_sel(regsrc_sel),
                .in0       (32'd1),
                .in1       (alu_result),
                .mux_out   (regsrc_mux)
        );
        
				register U_REGISTER(
							 .*,
				       .wd(regsrc_mux),
				       .rd0(rd0),
				       .rd1(rd1)
				);
        
        lt_comp U_LT_COMP(
                .a(rd0),
                .b(32'd10),
                .lt(lt)
        );
        
        alu U_ALU(
                .a         (rd0),
                .b         (rd1),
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
				input  logic [1:0]  wa,
				input  logic [1:0]  ra0,
				input  logic [1:0]  ra1,
        input  logic [31:0] wd,
        output logic [31:0] rd0,
        output logic [31:0] rd1
);

	logic [31:0] ram [0:3];

	always_ff @(posedge clk, posedge rst)begin
		if(rst) begin
			ram [2]<= 0;
			ram [3]<= 0;
		end else begin
			if (load) begin
				ram[wa] <= wd;
			end 
			rd0 <= ram[ra0];
			rd1 <= ram[ra1];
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
