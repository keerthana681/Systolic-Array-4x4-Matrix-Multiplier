`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module shiftreg(
    input clk,
    input load, rst,
    input [31:0] in,
    output reg [7:0] out

    );
    
    reg [31:0] shift;
    

    always @(posedge clk) begin
        if (rst) begin
            shift<= 32'd0;
            out<= 8'd0;
        end else if (load) begin
            shift<= in>>8;
            out<= in[7:0];
        end else begin
            out<= shift[7:0];
            shift<=shift>>8;
        end

    end
endmodule
