`timescale 1ns / 1ps


module delay_1(
    input clk, rst,
    input [7:0] in,
    output reg [7:0] out
    );
    
    always @(posedge clk) begin
        if (rst) begin
            out <= 8'd0;
        end else begin
            out<= in;
        end
    end
endmodule
