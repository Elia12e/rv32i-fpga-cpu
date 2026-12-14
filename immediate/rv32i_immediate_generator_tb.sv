`timescale 1ns/1ps

module rv32i_immediate_b_tb ();

    logic [31:0] instruction;
    logic [2:0]  immediate_type;
    logic signed [31:0] immediate;

    rv32i_immediate_generator inst1 (instruction, immediate_type, immediate);

    initial begin

        instruction = 	32'h00C1_0293;
        immediate_type = 3'd0;
    #1;
        if ( immediate !== 32'sd12)
            $fatal (1, "Test 1 failed");

    #1;
        instruction = 32'hFF41_0293;
    #1;
        if (immediate !== -32'sd12)
            $fatal(1, "Test 2 failed");

    #1;
        instruction = 32'h0051_2623;
        immediate_type = 3'd1;
    #1;
        if ( immediate !== 32'sd12)
            $fatal (1, "Test 3 failed");

    #1;
        instruction = 	32'hFE51_2A23;
    #1;
        if (immediate !== -32'sd12)
            $fatal(1, "Test 4 failed");

    #1;
        instruction = 	32'h0020_8463;
        immediate_type = 3'd2;
    #1;
        if ( immediate !== 32'sd8)
            $fatal (1, "Test 5 failed");

    #1;
        instruction = 32'hFE20_8CE3;
    #1;
        if (immediate !== -32'sd8)
            $fatal(1, "Test 6 failed");

    #1;
        instruction = 	32'h1234_50B7;
        immediate_type = 3'd3;
    #1;
        if ( immediate !== 32'h1234_5000)
            $fatal (1, "Test 7 failed");

    #1;
        instruction = 32'h8000_00B7;
    #1;
        if (immediate !== 32'h8000_0000)
            $fatal(1, "Test 8 failed");
    	
    #1;
        instruction = 32'h0080_00EF;
        immediate_type = 3'd4;
    #1;
        if ( immediate !== 32'sd8)
            $fatal (1, "Test 9 failed");

    #1;
        instruction = 32'hFF9F_F0EF;
    #1;
        if (immediate !== -32'sd8)
            $fatal(1, "Test 10 failed");
    #1;
        instruction = 3'd7;
    #1;
        if (immediate !== 32'sd0)
            $fatal(1, "Test 11 failed");
        

    $display("All tests passed");
    $finish;

    end
endmodule
