`timescale 1ns/1ps
module rv32i_pc_tb ();

logic clk;
logic reset;
logic enable;
logic [1:0]  next_pc_select;
logic [31:0] branch_target;
logic [31:0] jump_target;

logic [31:0] pc;
logic [31:0] pc_plus_4;

rv32i_pc inst1 (clk, reset, enable, next_pc_select, branch_target, jump_target, pc, pc_plus_4);

always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;
    enable = 0;
    next_pc_select = 2'd0;
    branch_target = 32'd0;
    jump_target = 32'd0;

    @(negedge clk);
    reset = 0;
    enable = 1;

    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'd4)
        $fatal(1,"Test 1 failed");
    $display("Test 1 passed");
    
    @(negedge clk);
    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'd8)
        $fatal(1,"Test 2 failed");
    $display("Test 2 passed");

    @(negedge clk);
    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'd12)
        $fatal(1,"Test 3 failed");
    $display("Test 3 passed");

    @(negedge clk);
    enable = 0;
    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'd12)
        $fatal(1,"Test 4 failed");
    $display("Test 4 passed");

    @(negedge clk);
    branch_target = 32'h0000_0040;
    next_pc_select = 2'b01;
    enable = 1;

    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'h0000_0040)
        $fatal(1,"Test 5 failed");
    $display("Test 5 passed");

    @(negedge clk);
    jump_target = 32'h0000_0044;
    next_pc_select = 2'b10;

    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'h0000_0044)
        $fatal(1,"Test 6 failed");
    $display("Test 6 passed");

    @(negedge clk);
    next_pc_select = 2'b11;

    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'h0000_0048)
        $fatal(1,"Test 7 failed");
    $display("Test 7 passed");

    @(negedge clk);
    reset = 1;

    @(posedge clk);
    #1; // Allow the PC nonblocking assignment to complete.
    if (pc !== 32'd0)
        $fatal(1,"Test 8 failed");
    $display("Test 8 passed");

    $display("All tests passed");
    $finish;

end
endmodule





