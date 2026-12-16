module rv32i_instruction_memory_tb;
    logic [31:0] address, instruction;

    rv32i_instruction_memory dut (
        .address(address),
        .instruction(instruction)
    );

    task automatic check(input logic [31:0] pc, expected);
        address = pc;
        #1;
        if (instruction !== expected)
            $fatal(1, "PC=%h expected=%h got=%h", pc, expected, instruction);
    endtask

    initial begin
        check(32'd0,  32'h0050_0093);  // addi x1, x0, 5
        check(32'd4,  32'h0030_8113);  // addi x2, x1, 3
        check(32'd8,  32'h0020_81b3);  // add  x3, x1, x2
        check(32'd12, 32'h0001_8213);  // addi x4, x3, 0

        // Unmapped and misaligned addresses must not alias valid words.
        check(32'd16, 32'd0);
        check(32'd2, 32'd0);
        check(32'h8000_0004, 32'd0);
        check(32'd4, 32'h0030_8113);
        $display("ALL INSTRUCTION MEMORY TESTS PASSED");
        $finish;
    end
endmodule
