`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// for a 4x4 matrix
module top_module(
    input clk, rst, load,
    
    input [31:0] a_row1, a_row2, a_row3, a_row4, b_col1, b_col2, b_col3, b_col4,
    
    output [255:0] final_matrix
    

    );
    
    wire [7:0] in1, in2, in3, in4, in5, in6, in7, in8;
    
    
    //the shiftreg outputs each 8 bit number from the given row/column
    shiftreg row1(clk, load, rst, a_row1, in1);
    shiftreg row2(clk, load, rst, a_row2, in2);
    shiftreg row3(clk, load, rst, a_row3, in3);
    shiftreg row4(clk, load, rst, a_row4, in4);
    
    shiftreg col1(clk, load, rst, b_col1, in5);
    shiftreg col2(clk, load, rst, b_col2, in6);
    shiftreg col3(clk, load, rst, b_col3, in7);
    shiftreg col4(clk, load, rst, b_col4, in8);
    
    //then the number is sent to a delay chain based on which row/column
    //in1 and in5 have no delay
    //in2 and in6 have 1 clock cycle delay
    //in3 and in7 have 2 clock cycle delay
    //in4 and in8 have 3 clock cycle delay
    
    wire [7:0] del_in2, del_in3, del_in4, del_in6, del_in7, del_in8;
    
    delay_1 del_row2(clk, rst, in2, del_in2);
    delay_1 del_col2(clk, rst, in6, del_in6);
    
    delay_2 del_row3(clk, rst, in3, del_in3);
    delay_2 del_col3(clk, rst, in7, del_in7);
    
    delay_3 del_row4(clk, rst, in4, del_in4);
    delay_3 del_col4(clk, rst, in8, del_in8);
    
    
    //then all of these are passed into each processing element
    //there are 16 processing elements, one for each box in the final matrix
    //rows passed right, columns passed down
    
    //internal wires to pass values through matrix
    wire [7:0] h00, h01, h02, h03;
    wire [7:0] h10, h11, h12, h13;
    wire [7:0] h20, h21, h22, h23;
    wire [7:0] h30, h31, h32, h33;
    
    wire [7:0] v00, v01, v02, v03;
    wire [7:0] v10, v11, v12, v13;
    wire [7:0] v20, v21, v22, v23;
    wire [7:0] v30, v31, v32, v33;
    
    
    pe _00 (clk, rst, in1, in5, h00, v00, final_matrix[15:0]);
    pe _01 (clk, rst, h00, del_in6, h01, v10, final_matrix[31:16]);
    pe _02 (clk, rst, h01, del_in7, h02, v20, final_matrix[47:32]);
    pe _03 (clk, rst, h02, del_in8, h03, v30, final_matrix[63:48]);
    
    pe _10 (clk, rst, del_in2, v00, h10, v01, final_matrix[79:64]);
    pe _11 (clk, rst, h10, v10, h11, v11, final_matrix[95:80]);
    pe _12 (clk, rst, h11, v20, h12, v21, final_matrix[111:96]);
    pe _13 (clk, rst, h12, v30, h13, v31, final_matrix[127:112]);
    
    pe _20 (clk, rst, del_in3, v01, h20, v02, final_matrix[143:128]);
    pe _21 (clk, rst, h20, v11, h21, v12, final_matrix[159:144]);
    pe _22 (clk, rst, h21, v21, h22, v22, final_matrix[175:160]);
    pe _23 (clk, rst, h22, v31, h23, v32, final_matrix[191:176]);
    
    pe _30 (clk, rst, del_in4, v02, h30, v03, final_matrix[207:192]);
    pe _31 (clk, rst, h30, v12, h31, v13, final_matrix[223:208]);
    pe _32 (clk, rst, h31, v22, h32, v23, final_matrix[239:224]);
    pe _33 (clk, rst, h32, v32, h33, v33, final_matrix[255:240]);
    
endmodule
