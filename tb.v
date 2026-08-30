`timescale 1ns / 1ps

module tb();

    // Testbench Signals
    reg clk;
    reg rst;
    reg load;

    reg [31:0] a_row1, a_row2, a_row3, a_row4;
    reg [31:0] b_col1, b_col2, b_col3, b_col4;

    wire [255:0] final_matrix;

    // Instantiate Top Module
    top_module uut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .a_row1(a_row1),
        .a_row2(a_row2),
        .a_row3(a_row3),
        .a_row4(a_row4),
        .b_col1(b_col1),
        .b_col2(b_col2),
        .b_col3(b_col3),
        .b_col4(b_col4),
        .final_matrix(final_matrix)
    );

    // 10ns Clock Generation (100 MHz)
    always #5 clk = ~clk;

    // Helper arrays for verifying results
    reg [15:0] expected_matrix [0:3][0:3];
    reg [15:0] actual_matrix   [0:3][0:3];
    integer r, c;
    integer errors;

    initial begin
        // Initialize Signals
        clk = 0;
        rst = 1;
        load = 0;
        errors = 0;

        a_row1 = 32'h0; a_row2 = 32'h0; a_row3 = 32'h0; a_row4 = 32'h0;
        b_col1 = 32'h0; b_col2 = 32'h0; b_col3 = 32'h0; b_col4 = 32'h0;

        // Reset Pulse
        #20;
        rst = 0;
        #10;

        // --- LOAD INPUT MATRICES ---
        // Matrix A (Rows stored MSB->LSB or LSB->MSB depending on shift order):
        // Row 1: [1, 2, 3, 4]  -> 0x04030201
        // Row 2: [5, 6, 7, 8]  -> 0x08070605
        // Row 3: [1, 1, 1, 1]  -> 0x01010101
        // Row 4: [2, 0, 2, 0]  -> 0x00020002
        a_row1 = 32'h04030201;
        a_row2 = 32'h08070605;
        a_row3 = 32'h01010101;
        a_row4 = 32'h00020002;

        // Matrix B (Columns stored LSB -> MSB):
        // Col 1: [1, 0, 1, 0]  -> 0x00010001
        // Col 2: [0, 1, 0, 1]  -> 0x01000100
        // Col 3: [2, 2, 0, 0]  -> 0x00000202
        // Col 4: [1, 2, 3, 4]  -> 0x04030201
        b_col1 = 32'h00010001;
        b_col2 = 32'h01000100;
        b_col3 = 32'h00000202;
        b_col4 = 32'h04030201;

        // Pulse LOAD for 1 clock cycle to trigger shift registers
        load = 1;
        #10;
        load = 0;

        // Clear input lines after loading so no leftover values get shifted
        a_row1 = 32'h0; a_row2 = 32'h0; a_row3 = 32'h0; a_row4 = 32'h0;
        b_col1 = 32'h0; b_col2 = 32'h0; b_col3 = 32'h0; b_col4 = 32'h0;

        // Wait for the full pipeline latency:
        // 4 values + max skew (3 cycles) + array traversal (3 cycles) = ~12-15 cycles
        #150;

        // --- EXPECTED MATRICES COMPUTATION (Software Reference) ---
        // Row 1 x Cols: [4, 6, 6, 30]
        expected_matrix[0][0] = 16'd4;  expected_matrix[0][1] = 16'd6;  
        expected_matrix[0][2] = 16'd6;  expected_matrix[0][3] = 16'd30;

        // Row 2 x Cols: [12, 14, 22, 70]
        expected_matrix[1][0] = 16'd12; expected_matrix[1][1] = 16'd14; 
        expected_matrix[1][2] = 16'd22; expected_matrix[1][3] = 16'd70;

        // Row 3 x Cols: [2, 2, 4, 10]
        expected_matrix[2][0] = 16'd2;  expected_matrix[2][1] = 16'd2;  
        expected_matrix[2][2] = 16'd4;  expected_matrix[2][3] = 16'd10;

        // Row 4 x Cols: [2, 0, 4, 8]
        expected_matrix[3][0] = 16'd4;  expected_matrix[3][1] = 16'd0;  
        expected_matrix[3][2] = 16'd4;  expected_matrix[3][3] = 16'd8;

        // --- UNPACK FINAL MATRIX OUTPUT ---
        for (r = 0; r < 4; r = r + 1) begin
            for (c = 0; c < 4; c = c + 1) begin
                actual_matrix[r][c] = final_matrix[(r*4 + c)*16 +: 16];
            end
        end

        // --- DISPLAY & VERIFY ---
        $display("\n==================================================");
        $display("             SYSTOLIC ARRAY TESTBENCH             ");
        $display("==================================================");

        $display("\nCALCULATED RESULT MATRIX:");
        for (r = 0; r < 4; r = r + 1) begin
            $display("[%d, %d, %d, %d]", 
                actual_matrix[r][0], actual_matrix[r][1], 
                actual_matrix[r][2], actual_matrix[r][3]);
        end

        // Self-checking verification loop
        for (r = 0; r < 4; r = r + 1) begin
            for (c = 0; c < 4; c = c + 1) begin
                if (actual_matrix[r][c] !== expected_matrix[r][c]) begin
                    $display("ERROR at PE[%0d][%0d]: Expected %0d, Got %0d", 
                             r, c, expected_matrix[r][c], actual_matrix[r][c]);
                    errors = errors + 1;
                end
            end
        end

        $display("\n--------------------------------------------------");
        if (errors == 0) begin
            $display(">>> TEST PASSED: Matrix Multiplication Correct! <<<");
        end else begin
            $display(">>> TEST FAILED: %0d mismatch(es) found. <<<", errors);
        end
        $display("--------------------------------------------------\n");

        $finish;
    end

endmodule