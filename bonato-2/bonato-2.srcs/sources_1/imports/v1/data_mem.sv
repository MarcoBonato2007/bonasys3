`timescale 1ns/1ps
`default_nettype none
`include "encodings.svh"

// TODO:
    // Test everything with riscv-arch-test
        // Make sure to limit test file memory range to 64 KiB

    // Test that this synthesizes properly
    // Design a basic test, e.g. address 0 can set LED's, write a basic program for this
    // and compile it, test the hex, etc.

    // After testing: create wrappers (interface) for three kinds of I/O ports:
        // Read-only: ignore any write attempts, reads work as usual
        // Inout:
            // For each individual pin have two pins
            // One decides whether the device is input/output, the other is for reading/writing
        // Output: have internal registers that drive these signals (assign)
            // then you can read/write to those registers directly
            // Note: need to figure out proper default values to output to everything
    // Then get the I/O to work in here

// Acts as part of the mem_wb pipeline register
// Addressing is only 16 bit (top 16 bits of addr are ignored)
module data_mem (
    input logic clk,

    // Processor signals
    input logic [31:0] addr,
    input mem_mode_e mem_mode,
    input size_e size,
    input logic [31:0] write_data,
    output logic [31:0] mem_out

    // // read-only I/O
    // input logic [15:0] sw,
    // input logic btn_c,
    // input logic btn_u, 
    // input logic btn_l,
    // input logic btn_r, 
    // input logic btn_d,
    // input logic rs_rx,

    // // inout I/O
    // inout logic [7:0] ja,
    // inout logic [7:0] jb,
    // inout logic [7:0] jc,
    // inout logic [7:0] jxadc,
    // inout logic ps2_clk,
    // inout logic ps2_data,
    // inout logic [3:0] qspi_db,

    // // output I/O
    // output logic [15:0] led,
    // output logic [6:0] seg, // combined with seg into 8 bits
    // output logic dp,
    // output logic [3:0] an,
    // output logic [3:0] vga_red,
    // output logic [3:0] vga_blue,
    // output logic [3:0] vga_green,
    // output logic hsync,
    // output logic vsync,
    // output logic rs_tx,
    // output logic qspi_csn
);
    (* ram_style = "block" *) logic [31:0] mem [(1<<14)-1:0]; // 64 KiB

    logic [3:0] we;
    always_comb begin
        we = 4'b0;
        unique case (size)
            SIZE_BYTE: we[addr[1:0]] = 1'b1;
            SIZE_HALF: we[addr[1]*2 +: 2] = 2'b11;
            SIZE_WORD: we = 4'b1111;
        endcase
    end

    always_ff @(posedge clk) begin
        if (mem_mode == MEM_READ) begin
            // word/half/byte read is done by extractor.sv module in writeback stage
            mem_out <= mem[addr[15:2]];
        end
        else if (mem_mode == MEM_WRITE) begin
            integer i;
            for (i=0; i<4; i=i+1) begin
                if (we[i]) begin
                    mem[addr[15:2]][i*8 +: 8] <= write_data[i*8 +: 8];
                end
            end
        end
    end

endmodule
