`timescale 1ns / 1ps
// =============================================================================
// Instruction ROM: 32-bit x 1024 words (4KB)
// Loads machine code from rv32i_instr.rom at simulation/synthesis init
// =============================================================================
module instr_rom (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);
    logic [31:0] rom [0:1023];

    initial begin
        $readmemh("rv32i_instr.rom", rom);
    end

    assign instr = rom[instr_addr[11:2]];
endmodule
