`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Marco Bonato
// 
// Create Date: 20.10.2026 21:27:57
// Design Name: 
// Module Name: uart_hello_world
// Project Name: uart-hello-world
// Target Devices: Basys 3
// Tool Versions: 2026.1
// Description: send "Hello World!" via UART when btnC is pressed
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

const logic [7:0] hello_world_ascii [0:13] = {
    8'h48, // 'H'
    8'h65, // 'e'
    8'h6C, // 'l'
    8'h6C, // 'l'
    8'h6F, // 'o'
    8'h20, // ' '
    8'h57, // 'W'
    8'h6F, // 'o'
    8'h72, // 'r'
    8'h6C, // 'l'
    8'h64, // 'd'
    8'h21, // '!'
    8'h0A, // '\n'
    8'h0D  // '\r'
};

module uart_hello_world(
    input logic clk,
    input logic btnC,
    output logic RsTx
);
    logic btnC_disabled;
    logic btnC_ff1;
    logic btnC_ff2;

    logic [7:0] num_pending = 0; // number of pending hello worlds to send
    logic [3:0] ptr = 0; // index of byte to send
    logic [7:0] byte_to_send = 0;
    logic is_uart_ready; // from uart
    logic send_to_uart = 0; // set to 1 when sending a byte to uart

    to_uart to_uart_i (
        .clk (clk),
        .byte_in (byte_to_send),
        .receiving (send_to_uart),
        .ready (is_uart_ready),
        .RsTx (RsTx)
    );

    always_ff @(posedge clk) begin
        // Button debouncing
        btnC_ff1 <= btnC;
        btnC_ff2 <= btnC_ff1;
        if (btnC_ff2 && !btnC_disabled) begin
            btnC_disabled <= 1;
            num_pending <= num_pending + 1;
        end
        else if (!btnC_ff2) begin
            btnC_disabled <= 0;
        end

        // Sending to uart
        if (num_pending > 0 && is_uart_ready && !send_to_uart) begin
            byte_to_send <= hello_world_ascii[ptr];
            if (ptr == 13) begin
                num_pending <= num_pending - 1;
            end
            ptr <= (ptr + 1) % 14;
            send_to_uart <= 1;
        end
        else begin
            send_to_uart <= 0;
        end
    end

endmodule
