`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Marco Bonato
// 
// Create Date: 15.11.2026 11:28:05
// Design Name: 
// Module Name: led_pwm
// Project Name: led-pwm
// Target Devices: Basys 3
// Tool Versions: 2026.1
// Description: Modulate LED brightness with 16 levels, control with buttons
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module led_pwm(
    input logic clk,
    input logic btnU,
    input logic btnD,
    output logic led
);
    localparam int N = 8;
    logic [N-1:0] brightness = (1 << (N-1))-1; // often called duty cycles
    logic [N-1:0] max = (1 << (N-1))-1;
    logic [N-1:0] counter = 0;

    logic btnU_disabled;
    logic btnU_ff1;
    logic btnU_ff2;
    logic btnD_disabled;
    logic btnD_ff1;
    logic btnD_ff2;
    
    assign led = (counter < brightness) ? 1'b1 : 1'b0;

    always_ff @(posedge clk) begin
        counter <= (counter + 1) % max;
        
        // Button press handling
        btnU_ff1 <= btnU;
        btnU_ff2 <= btnU_ff1;
        btnD_ff1 <= btnD;
        btnD_ff2 <= btnD_ff1;

        if (btnU_ff2 && !btnU_disabled) begin // increase brightness
            btnU_disabled <= 1;
            brightness <= brightness + 20;
        end
        else if (!btnU_ff2) begin
            btnU_disabled <= 0;
        end

        if (btnD_ff2 && !btnD_disabled) begin // decrease brightness
            btnD_disabled <= 1;
            brightness <= brightness - 20;
        end
        else if (!btnD_ff2) begin
            btnD_disabled <= 0;
        end
    end
    
endmodule
