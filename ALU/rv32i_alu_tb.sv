`timescale 1ns/1ps

module rv32i_alu_tb ();

logic signed [31:0] operand_a;
logic signed [31:0] operand_b;
logic        [3:0]  alu_operation;

logic        [31:0] result;
logic               zero;

rv32i_alu inst1 (operand_a, operand_b, alu_operation, result, zero);


initial begin
    operand_a = 32'd0;
    operand_b = 32'd0;
    alu_operation = 4'd0;

    #1;
    operand_a = 32'd20;
    operand_b = 32'd30;
    alu_operation = 4'd0;

    #1;
    if (result !== 32'd50)
        $fatal(1,"ADD failed");
    $display("ADD passed");

    #1;
    alu_operation = 4'd1;

    #1;
    if (result !== -32'd10)
        $fatal(1,"SUB failed");
    $display("SUB passed");

    #1;
    operand_a = 32'd15;
    operand_b = 32'd15;

    #1;
    if (result !== 32'd0 || zero !== 1'b1)
        $fatal(1,"ZERO failed");
    $display("ZERO passed");
    
    #1;
    operand_a = 32'hA5A5A5A5;
    operand_b = 32'h0F0F0F0F;
    alu_operation = 4'd2;

    #1;
    if (result !== 32'h05050505)
        $fatal(1,"AND failed");
    $display("AND passed");

    #1;
    alu_operation = 4'd3;

    #1;
    if (result !== 32'hAFAFAFAF)
        $fatal(1,"OR failed");
    $display("OR passed");

    #1;
    alu_operation = 4'd4;

    #1;
    if (result !== 32'hAAAAAAAA)
        $fatal(1,"XOR failed");
    $display("XOR passed");

    #1;
    operand_a = 32'd1;
    operand_b = 32'd31;
    alu_operation = 4'd5;

    #1;
    if (result !== 32'h80000000)
        $fatal(1,"SLL failed");
    $display("SLL passed");
    
    #1;
    operand_a = 32'h80000000;
    operand_b = 32'd1;
    alu_operation = 4'd6;

    #1;
    if (result !== 32'h40000000)
        $fatal(1,"SRL failed");
    $display("SRL passed");

    #1;
    operand_a = 32'h80000000;
    operand_b = 32'sd1;
    alu_operation = 4'd7;

    #1;
    if (result !== 32'hC0000000)
        $fatal(1,"SRA failed");
    $display("SRA passed");

    #1;
    operand_a = -32'sd1;
    operand_b = 32'sd1;
    alu_operation = 4'd8;

    #1;
    if (result !== 32'd1)
        $fatal(1,"SLT failed");
    $display("SLT passed");

    #1;
    operand_a = 32'hFFFFFFFF;
    operand_b = 32'd1;
    alu_operation = 4'd9;

    #1;
    if (result !== 32'd0)
        $fatal(1,"SLTU failed");
    $display("SLTU passed");

    #1;
    $finish;    
end
endmodule
// iverilog -g2012 -o alu_sim rv32i_alu.sv rv32i_alu_tb.sv