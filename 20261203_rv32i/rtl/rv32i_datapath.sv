`timescale 1ns / 1ps
module rv32i_datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic [ 9:0] alu_control,
    output logic [31:0] pc
);

    logic [31:0] RD1, RD2, alu_result;

    register_file U_REG_FILE (
        .*,
        .RA1(instr[19:15]),
        .RA2(instr[24:20]),
        .WA (instr[11:7]),
        .WD (alu_result),
        .RD1(RD1),
        .RD2(RD2)
    );

    alu U_ALU (
        .in1        (RD1),
        .in2        (RD2),
        .alu_control(alu_control),
        .alu_result (alu_result)
    );

    program_counter U_PROGRAM_COUNTER (.*);

endmodule

module register_file (
    input  logic        clk,
    input  logic        rf_we,
    input  logic [ 4:0] RA1,
    input  logic [ 4:0] RA2,
    input  logic [ 4:0] WA,
    input  logic [31:0] WD,
    output logic [31:0] RD1,
    output logic [31:0] RD2
);

    logic [31:0] register_file[1:31];

    // // To initial for trestbench
    // integer i;
    // initial begin
    //     for (i =1; i<32; i++) begin
    //         register_file[i] = i;
    //     end
    // end

    always_ff @(posedge clk) begin
        if (rf_we) begin
            register_file[WA] <= WD;
        end
    end

    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
endmodule

module alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [ 9:0] alu_control,    //왜 10ㅂ비트를 쓸까? -> funct3 +  funct7
    output logic [31:0] alu_result
);

    always_comb begin
        alu_result = 32'd0; 
        case (alu_control)
            10'b000_000_0000: begin  //ADD
                alu_result = in1 + in2;
            end 
            10'b000_010_0000: begin  //SUB
                alu_result = in1 - in2;
            end
            10'b100_000_0000: begin  //XOR
                alu_result = in1 ^ in2;
            end
            10'b110_000_0000: begin  //OR
                alu_result = in1 | in2;
            end
            10'b111_000_0000: begin  //AND
                alu_result = in1 & in2;
            end
            10'b001_000_0000: begin  //SHIFT LEFT LOGICAL
                alu_result = in1 << in2[4:0];   //  시프트의 양값은 모든 비트를 쓰 지않음 32를 채울수있는 하위 5비트만 사용
            end
            10'b101_000_0000 : begin // SHIFT RIGHT LOGICAL
                alu_result = in1 >> in2[4:0];        
            end
            10'b101_010_0000 : begin // SHIFT RIGHT ARITH
                alu_result = signed'(in1) >>> in2[4:0];        
            end
            10'b010_000_0000 : begin //Set Less then
                alu_result = (signed'(in1) < signed'(in2));
            end
            10'b011_000_0000 : begin //Set Less then (U)
                alu_result = (unsigned'(in1) < unsigned'(in2));
            end
        endcase
    end

endmodule

module program_counter (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] pc
);

    logic [31:0] pc_next;

    pc_alu U_PC_ALU (
        .in1      (pc),
        .in2      (32'd4),
        .pc_result(pc_next)
    );

    register_pc U_REGISTER_PC (
        .*,
        .pc_d(pc_next),
        .pc_q(pc)
    );


endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc_d,
    output logic [31:0] pc_q
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            pc_q <= 32'd0;
        end else begin
            pc_q <= pc_d;
        end
    end

endmodule
module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);

    assign pc_result = in1 + in2;

endmodule
