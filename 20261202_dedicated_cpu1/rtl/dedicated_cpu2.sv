

module dedicated_cpu2(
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
        input   logic       clk,
        input   logic       rst,
        input   logic       lt,
				output  logic			  regsrc_sel,
				output  logic	[1:0] ra0,
				output  logic	[1:0] ra1,
				output  logic	[1:0] wa,
				output  logic	      load,
        output  logic       out_sel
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
								ra0        = 2'b00;
								ra1				 = 2'b00;
								wa				 = 2'b00;
                out_sel    = 1'b0;

                case (c_state)
                        S1: begin               // int a = 0
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'b00;
																ra1				 = 2'b00;
																wa				 = 2'b10;
                                out_sel    = 1'b0;
                                n_state    = S2;
                        end
                        S2: begin               //int sum = 0
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'b00;
																ra1				 = 2'b00;
																wa				 = 2'b11;
                                out_sel    = 1'b0;
																n_state		 = S3;
                        end
                        S3: begin               //load register_file [1] =1
																regsrc_sel = 1'b0;
																load			 = 1'b1;
																ra0        = 2'b00;
																ra1				 = 2'b00;
																wa				 = 2'b01;
                                out_sel    = 1'b0;
																n_state		 = S4;
                        end
                        S4: begin               // while(a<10)
																regsrc_sel = 1'b0;
																load			 = 1'b0;
																ra0        = 2'b10;
																ra1				 = 2'b00;
																wa				 = 2'b00;
                                out_sel    = 1'b0;
                                if (!lt) begin
                                        n_state  = S7;
                                end else begin
                                        n_state  = S5;
                                end
                        end
                        S5: begin               // a = a + 1
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'b10;
																ra1				 = 2'b01;
																wa				 = 2'b10;
                                out_sel    = 1'b0;
                                n_state    = S6;
                        end
                        S6: begin               // sum = sum + a
																regsrc_sel = 1'b1;
																load			 = 1'b1;
																ra0        = 2'b10;
																ra1				 = 2'b11;
																wa				 = 2'b11;
                                out_sel    = 1'b0;
                                n_state    = S4;
                        end

                        S7: begin               // out = sum
																regsrc_sel = 1'b0;
																load			 = 1'b0;
																ra0        = 2'b00;
																ra1				 = 2'b11;
																wa				 = 2'b00;
                                out_sel    = 1'b1;
                                n_state    = S7;
                        end
                endcase
        end
endmodule


module data_path(
        input  logic         clk,
        input  logic         rst,
				// register_file
				input  logic				 regsrc_sel,
				input  logic	[1:0]  ra0,
				input  logic	[1:0]  ra1,
				input  logic	[1:0]  wa,
				input  logic	       load,
				// out
				input  logic	       out_sel,
        output logic         lt,
        output logic  [31:0] out
);

        logic [31:0] alu_result,regsrc_mux;
				logic [31:0] rd0, rd1;

        assign out = (out_sel) ? rd1: 32'hz;


        mux_2x1 U_REGSRC_MUX(
								.src_sel   (regsrc_sel),
                .in0       (32'd1),
                .in1       (alu_result),
                .mux_out   (regsrc_mux)
        );
        
				register_file U_REG_FILE(
							 .*,
				       .wd    (regsrc_mux),
				       .rd0   (rd0),
				       .rd1   (rd1)
				);
        
        lt_comp U_LT_COMP(
                .a    (rd0),
                .b    (32'd10),
                .lt   (lt)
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

module register_file(
        input  logic        clk,
        input  logic        load,
				input  logic [1:0]  ra0,
				input  logic [1:0]  ra1,
				input  logic [1:0]  wa,
        input  logic [31:0] wd,
        output logic [31:0] rd0,
        output logic [31:0] rd1
);

	logic [31:0] register_file [1:3];

	always_ff @(posedge clk)begin
			if (load) begin
				register_file[wa] <= wd;
			end 
	end

	assign rd0 = (ra0) ? register_file[ra0] : 32'd0;
	assign rd1 = (ra1) ? register_file[ra1] : 32'd0;

endmodule

module alu(
        input  logic [31:0] a,
        input  logic [31:0] b,
        output logic [31:0] alu_result
);

        assign alu_result = a +b;
endmodule
