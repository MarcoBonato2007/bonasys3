`timescale 1ns/1ps
`default_nettype none

// Acts as part of the if_id pipeline register
module instr_mem (
    input logic clk,
    input logic [31:0] addr,
    output logic [31:0] instr
); 
    (* ram_style = "block" *) logic [31:0] rom [(1<<14)-1:0]; // 64 KiB

    initial begin
        $readmemh("test_program.hex", rom);
    end

    always_ff @(posedge clk) begin
        instr <= rom[addr[15:2]];
    end

endmodule
