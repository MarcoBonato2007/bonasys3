`timescale 1ns/1ps
`include "encodings.svh"

// Extracts and sign extends a byte/half/word from the memory out in the writeback stage
module extractor (
    input logic [2:0] funct3,
    input logic [1:0] addr_bottom2,
    input logic [31:0] mem_out,
    output logic [31:0] extracted_mem_out
);
    logic sign_ext;
    size_e size;
    logic [15:0] half_val;
    logic [7:0] byte_val;

    always_comb begin
        sign_ext = !funct3[2];
        size = size_e'(funct3[1:0]);
        half_val = mem_out[addr_bottom2[1]*16 +: 16];
        byte_val = mem_out[addr_bottom2*8 +: 8];

        unique case (size)
            SIZE_BYTE: extracted_mem_out = {{24{sign_ext & byte_val[7]}}, byte_val};
            SIZE_HALF: extracted_mem_out = {{16{sign_ext & half_val[15]}}, half_val};
            default: extracted_mem_out = mem_out; // SIZE_WORD
        endcase
    end
endmodule
