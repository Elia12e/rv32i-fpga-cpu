`timescale 1ns/1ps

module rv32i_cpu_tb;

    logic clk;
    logic reset;
    logic [31:0] pc;
    logic [31:0] instruction;
    logic [31:0] alu_result;
    logic instruction_valid;

    rv32i_cpu dut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .alu_result(alu_result),
        .instruction_valid(instruction_valid)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b1;

        @(posedge clk);
        #1;
        if (pc !== 32'd0)
            $fatal(1, "PC reset failed");

        @(negedge clk);
        reset = 1'b0;
        #1;

        // addi x1, x0, 5
        if (pc !== 32'd0 || instruction !== 32'h00500093 ||
            alu_result !== 32'd5 || instruction_valid !== 1'b1)
            $fatal(1, "First ADDI failed");
        $display("First ADDI passed: x1 = 5");

        // addi x2, x1, 3
        @(posedge clk);
        #1;
        if (pc !== 32'd4 || instruction !== 32'h00308113 ||
            alu_result !== 32'd8 || instruction_valid !== 1'b1)
            $fatal(1, "Second ADDI failed");
        $display("Second ADDI passed: x2 = 8");

        // add x3, x1, x2
        @(posedge clk);
        #1;
        if (pc !== 32'd8 || instruction !== 32'h002081B3 ||
            alu_result !== 32'd13 || instruction_valid !== 1'b1)
            $fatal(1, "ADD failed");
        $display("ADD passed: x3 = 13");

        // addi x4, x3, 0 -- also verifies that x3 was written back.
        @(posedge clk);
        #1;
        if (pc !== 32'd12 || instruction !== 32'h00018213 ||
            alu_result !== 32'd13 || instruction_valid !== 1'b1)
            $fatal(1, "Register writeback failed");
        $display("Register writeback passed: x4 = 13");

        // The next instruction is unsupported, so the CPU must stop.
        @(posedge clk);
        #1;
        if (pc !== 32'd16 || instruction !== 32'd0 || instruction_valid !== 1'b0)
            $fatal(1, "End of program failed");

        @(posedge clk);
        #1;
        if (pc !== 32'd16)
            $fatal(1, "CPU did not stop on the unsupported instruction");
        $display("CPU stopped at the end of the program");

        force dut.instruction = 32'h0020_8463;
        @(posedge clk);
        #1;
        if (pc !== 32'd20)
            $fatal(1, "BEQ x1, x2, +8 should fall through");

        force dut.instruction = 32'hFE20_9CE3;
        @(posedge clk);
        #1;
        release dut.instruction;
        if (pc !== 32'd12)
            $fatal(1, "BNE x1, x2, -8 should branch backward");

        @(posedge clk);
        #1;
        if (pc !== 32'd16 || dut.regfile.registers[4] !== 32'd13)
            $fatal(1, "Execution did not resume at the branch target");

        $display("ALL CPU TESTS PASSED");
        $finish;
    end
endmodule
