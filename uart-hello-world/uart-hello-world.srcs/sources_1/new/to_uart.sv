`timescale 1ns / 1ps


// A module should only set receiving = 1 when ready = 1
// Unexpected behaviour may occur if this is not respected
module to_uart(
    input logic clk,
    input logic [7:0] byte_in,
    input logic receiving,
    output logic ready,
    output logic RsTx = 1
);
    logic [13:0] counter = 0; // count to 10417 for 9600 baud rate
    logic [9:0] byte_to_send = 0; // padded with start/stop bits
    logic [3:0] remaining_to_send = 0; // number of bits left to send
    assign ready = remaining_to_send == 0;

    always_ff @(posedge clk) begin
        counter <= counter + 1;
        if (counter >= 14'd10417) begin // 10417
            counter <= 0;
            if (remaining_to_send > 0) begin
                RsTx <= byte_to_send[0];
                byte_to_send <= byte_to_send >> 1;
                remaining_to_send <= remaining_to_send - 1;
            end
            else begin
                RsTx <= 1; // if nothing is sending, keep UART idle
            end
        end

        if (receiving) begin
            byte_to_send <= {1'b1, byte_in, 1'b0}; // start bit 0, stop bit 1
            remaining_to_send <= 4'b1010;
        end

    end

endmodule

