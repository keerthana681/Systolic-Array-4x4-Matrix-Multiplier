`timescale 1ns / 1ps

module pe(
    input clk,
    input rst,
    input [7:0] a, b,
    output reg [7:0] outa, outb,
    output reg [15:0] acc

    );
    
    always @(posedge clk) begin
        if (rst) begin
            acc <= 16'd0;
            outa<= 8'd0;
            outb<=8'd0;
        end else begin
            acc <= (a*b) + acc;
            outa <= a;
            outb <= b;
        end
    end
    
endmodule
