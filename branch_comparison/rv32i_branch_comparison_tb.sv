module rv32i_branch_comparison_tb;
    logic [31:0] rs1_data, rs2_data;
    logic [2:0] funct3;
    logic branch_condition;

    rv32i_branch_comparison dut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .branch_condition(branch_condition)
    );

    task automatic check(
        input logic [2:0] op,
        input logic [31:0] a, b,
        input logic expected
    );
        funct3 = op;
        rs1_data = a;
        rs2_data = b;
        #1;
        if (branch_condition !== expected)
            $fatal(1, "funct3=%b rs1=%h rs2=%h expected=%b got=%b",
                   op, a, b, expected, branch_condition);
    endtask

    initial begin
        check(3'b000, 32'd5, 32'd5, 1'b1);
        check(3'b000, 32'd5, 32'd6, 1'b0);
        check(3'b001, 32'd5, 32'd5, 1'b0);
        check(3'b001, 32'd5, 32'd6, 1'b1);

        // The signed and unsigned orderings reverse across the sign bit.
        check(3'b100, 32'h8000_0000, 32'h7fff_ffff, 1'b1);
        check(3'b101, 32'h8000_0000, 32'h7fff_ffff, 1'b0);
        check(3'b110, 32'h8000_0000, 32'h7fff_ffff, 1'b0);
        check(3'b111, 32'h8000_0000, 32'h7fff_ffff, 1'b1);
        check(3'b100, 32'd0, 32'hffff_ffff, 1'b0);
        check(3'b101, 32'd0, 32'hffff_ffff, 1'b1);
        check(3'b110, 32'd0, 32'hffff_ffff, 1'b1);
        check(3'b111, 32'd0, 32'hffff_ffff, 1'b0);

        check(3'b100, 32'd7, 32'd7, 1'b0);
        check(3'b101, 32'd7, 32'd7, 1'b1);
        check(3'b110, 32'd7, 32'd7, 1'b0);
        check(3'b111, 32'd7, 32'd7, 1'b1);

        // Same-sign operands also require comparing the lower 31 bits.
        check(3'b100, -32'd2, -32'd1, 1'b1);
        check(3'b101, -32'd1, -32'd2, 1'b1);
        check(3'b110, 32'd1, 32'd2, 1'b1);
        check(3'b111, 32'd1, 32'd2, 1'b0);
        check(3'b100, 32'd2, 32'd1, 1'b0);
        check(3'b101, 32'd1, 32'd2, 1'b0);
        check(3'b110, -32'd1, -32'd2, 1'b0);
        check(3'b111, -32'd1, -32'd2, 1'b1);

        // Drive a true condition before each reserved code to catch stale outputs.
        check(3'b010, 32'd0, 32'd0, 1'b0);
        check(3'b001, 32'd0, 32'd1, 1'b1);
        check(3'b011, 32'd0, 32'd1, 1'b0);
        $display("ALL BRANCH COMPARISON TESTS PASSED");
        $finish;
    end
endmodule
