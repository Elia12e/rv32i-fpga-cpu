`timescale 1ns/1ps

module rv32i_immediate_i_tb;

logic [31:0] instruction;
logic [31:0] immediate;

rv32i_immediate_i inst1 (instruction, immediate);

initial begin

    instruction = 32'h00C0_0093;
#1;
    if ( immediate !== 32'sd12)
        $fatal (1, "Test 1 failed");
    $display ("Test 1 passed");

#1;
    instruction = 32'hFFF0_0093;

#1;
    if ( immediate !== -32'sd1)
        $fatal (1, "Test 2 failed");
    $display ("Test 2 passed");

#1;
    instruction = 32'h8000_0093;
#1;
    if ( immediate !== -32'sd2048)
        $fatal (1, "Test 3 failed");
    $display ("Test 3 passed");

#1;
    instruction = 32'h7FF0_0093;
#1;
    if ( immediate !== 32'sd2047)
        $fatal (1, "Test 4 failed");
    $display ("Test 4 passed");
#1;
    instruction = 32'h0000_0093;
#1;
    if ( immediate !== 32'sd0)
        $fatal (1, "Test 5 failed");
    $display ("Test 5 passed");

#1;
    $display("All Test passed");
    $finish;
    end
endmodule