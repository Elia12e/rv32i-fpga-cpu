`timescale 1ns/1ps

module rv32i_instruction_fields_tb;

logic [31:0] instruction;
logic [6:0]  opcode;
logic [4:0]  rd;
logic [2:0]  funct3;
logic [4:0]  rs1;
logic [4:0]  rs2;
logic [6:0]  funct7;

rv32i_instruction_fields dut (
    .instruction(instruction),
    .opcode(opcode),
    .rd(rd),
    .funct3(funct3),
    .rs1(rs1),
    .rs2(rs2),
    .funct7(funct7)
);

initial begin
    instruction = 32'h0020_81B3;
#1;
    if (opcode !== 7'h33 || rd !== 5'd3 || funct3 !== 3'd0 || rs1 !== 5'd1 
        || rs2 !== 5'd2 || funct7 !== 7'h00)
        $fatal (1, "Test 1 failed");
    $display ("Test 1 passed");

#1;
    instruction = 32'h4073_02B3;
#1;
    if (opcode !== 7'h33 || rd !== 5'd5 || funct3 !== 3'd0 || rs1 !== 5'd6  
            || rs2 !== 5'd7 || funct7 !== 7'h20)
            $fatal (1, "Test 2 failed");
        $display ("Test 2 passed");

#1;
    instruction = 32'h00C5_E533;
#1;
    if (opcode !== 7'h33 || rd !== 5'd10 || funct3 !== 3'd6 || rs1 !== 5'd11 
        || rs2 !== 5'd12 || funct7 !== 7'h00)
        $fatal (1, "Test 3 failed");
    $display ("Test 3 passed");

#1;
    instruction = 32'h00C4_A403;
#1;
    if (opcode !== 7'h03 || rd !== 5'd8 || funct3 !== 3'd2 || rs1 !== 5'd9 )
        $fatal (1, "Test 4 failed");
    $display ("Test 4 passed");



        $display("ALL FIELD-EXTRACTOR TESTS PASSED");
        $finish;
    end

endmodule