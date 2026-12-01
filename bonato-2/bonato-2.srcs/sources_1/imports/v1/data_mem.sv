`timescale 1ns/1ps
`default_nettype none
`include "encodings.svh"

// TODO:
    // Identify the following:
        // Which signals are input, output and inout
        // Which signals should be read-only (e.g. rs_rx)
        // For output signals, use registers to track their values so you can support reads
        // Think about how to make inouts work

    // Consider using logic[N:0] x instead of logic x[N:0]
    // Figure out how to get vivado block RAM to work
        // restrict the memory range (take in 32 bits, use only the bottom x bits)
        // I will use 64 KiB for instructions and 64 KiB for data
        // So instructions and data will have 16 address bits
        // What signals does it take?
    // If clocked, remove instr from its pipeline reg and pass it directly to the next stage
        // always_ff @(posedge clk) begin
        //     instr <= rom.exists(addr) ? rom[addr]: 32'b0; // modify to 16 bits only
        // end

module data_mem (
    input logic clk,

    input logic [31:0] addr,
    input mem_mode_e mem_mode,
    input logic [2:0] funct3,
    input logic [31:0] write_data,

    input logic sw[15:0],
    input logic btn_c,
    input logic btn_u, 
    input logic btn_l,
    input logic btn_r, 
    input logic btn_d,
    input logic ja[7:0],
    input logic jb[7:0],
    input logic jc[7:0],
    input logic jxadx[7:0],
    input logic rs_rx,
    input logic ps2_clk,
    input logic ps2_data,
    input logic qspi_db[3:0],
    input logic qspi_csn,
    input logic [31:0] addr,

    output logic [31:0] mem_out, 

    output logic led[15:0],
    output logic seg[6:0], // could store this as 8 bits (combined with seg)
    output logic dp,
    output logic an[3:0],
    output logic vga_red[3:0],
    output logic vga_blue[3:0],
    output logic vga_green[3:0],
    output logic hsync,
    output logic vsync,
    output logic rs_tx
);
    // Associative array to simulate the entire 32-bit addressing space
    logic [7:0] mem [logic [31:0]];

    logic sign_ext = !funct3[2];
    size_e size = size_e'(funct3[1:0]);

    // Memory reads are combinational, can be easily changed later
    // Just remember to remove mem_out from the pipeline reg
    always_comb begin
        if (mem_mode == MEM_READ) begin
            logic [31:0] temp;
            unique case (size)
                SIZE_BYTE: begin
                    temp[7:0] = mem.exists(addr) ? mem[addr] : 8'b0;
                    temp[31:8] = sign_ext ? {{24{temp[7]}}} : 24'b0;
                end
                SIZE_HALF: begin
                    temp[7:0] = mem.exists(addr) ? mem[addr] : 8'b0;
                    temp[15:8] = mem.exists(addr+1) ? mem[addr+1] : 8'b0;
                    temp[31:16] = sign_ext ? {{16{temp[15]}}} : 16'b0;
                end
                SIZE_WORD: begin
                    temp[7:0] = mem.exists(addr) ? mem[addr] : 8'b0;
                    temp[15:8] = mem.exists(addr+1) ? mem[addr+1] : 8'b0;
                    temp[23:16] = mem.exists(addr+2) ? mem[addr+2] : 8'b0;
                    temp[31:24] = mem.exists(addr+3) ? mem[addr+3] : 8'b0;
                end
                default: begin 
                    temp = 32'b0;
                end
            endcase
            mem_out = temp;
        end
    end

    always_ff @(posedge clk) begin
        /* verilator lint_off BLKSEQ */
        if (mem_mode == MEM_WRITE) begin
            unique case (size)
                SIZE_BYTE: begin
                    mem[addr] = write_data[7:0];
                end
                SIZE_HALF: begin
                    mem[addr] = write_data[7:0];
                    mem[addr+1] = write_data[15:8];
                end
                SIZE_WORD: begin
                    mem[addr] = write_data[7:0];
                    mem[addr+1] = write_data[15:8];
                    mem[addr+2] = write_data[23:16];
                    mem[addr+3] = write_data[31:24];
                end
                default: begin end
            endcase
        end
        /* verilator lint_on BLKSEQ */
    end

endmodule
