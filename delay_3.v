`timescale 1ns / 1ps


module delay_3(
    input clk, rst,
    input [7:0] in,
    output reg [7:0] out
    );
    
    reg [7:0] wait1, wait2;
    
    always @(posedge clk) begin
        if (rst) begin
            out <= 8'd0;
            wait1<=8'd0;
            wait2<=8'd0;
        end else begin
            wait1<= in;
            wait2<=wait1;
            out<=wait2;
        end
    end
endmodule
