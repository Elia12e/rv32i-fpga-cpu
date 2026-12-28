`timescale 1ns/1ps

// Simulation-only ROM for the interactive demo. Do not compile it together
// with the project's normal instruction memory module of the same name.
module rv32i_instruction_memory (
    input  logic [31:0] address,
    output logic [31:0] instruction
);
    logic [31:0] memory [0:255];
    string program_file;
    integer length;

    initial begin
        if (!$value$plusargs("program=%s", program_file) ||
            !$value$plusargs("length=%d", length) || length < 1 || length > 256)
            $fatal(1, "Missing or invalid demo program");
        $readmemh(program_file, memory, 0, length - 1);
    end

    always_comb begin
        instruction = 32'd0;
        if (address[1:0] == 2'b00 && (address >> 2) < length)
            instruction = memory[address[9:2]];
    end
endmodule

module rv32i_demo_tb;
    logic clk = 0;
    logic reset = 1;
    logic [31:0] pc, instruction, alu_result;
    logic instruction_valid;

    integer length;
    integer steps = 0;
    logic was_branch;
    logic [4:0] rd;
    logic [31:0] current_pc, written_value;

    rv32i_cpu dut (clk, reset, pc, instruction, alu_result, instruction_valid);

    always #5 clk = ~clk;

    initial begin
        if (!$value$plusargs("length=%d", length))
            $fatal(1, "Missing program length");

        @(posedge clk);
        @(negedge clk);
        reset = 0;
        #1;

        while (pc !== length * 4) begin
            if (steps >= 10000)
                $fatal(1, "Demo exceeded 10000 instructions at PC %0d", pc);
            steps = steps + 1;
            if (instruction_valid !== 1'b1)
                $fatal(1, "Unsupported instruction %08h at PC %0d", instruction, pc);

            current_pc = pc;
            was_branch = dut.branch_enable;
            rd = instruction[11:7];
            @(posedge clk);
            #1;

            if (was_branch) begin
                $display("  PC=%-3d  branch -> PC=%0d", current_pc, pc);
            end else begin
                written_value = (rd == 0) ? 32'd0 : dut.regfile.registers[rd];
                $display("  PC=%-3d  x%0d = %0d (0x%08h)", current_pc, rd,
                         $signed(written_value), written_value);
            end
        end

        $display("Program finished.");
        $finish;
    end
endmodule
