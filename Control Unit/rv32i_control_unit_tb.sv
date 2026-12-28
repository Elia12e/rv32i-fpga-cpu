`timescale 1ns/1ps

module rv32i_control_unit_tb ();

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    logic       reg_write;
    logic       alu_src_imm;
    logic [3:0] alu_operation;
    logic [2:0] immediate_type;
    logic       instruction_valid;
    logic       branch_enable;

    rv32i_control_unit dut (opcode, funct3, funct7, reg_write,
                            alu_src_imm, alu_operation, immediate_type,
                            instruction_valid, branch_enable);

    initial begin
        // ADDI
        opcode = 7'b0010011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd0 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "ADDI failed");
        $display("ADDI passed");

        // Negative ADDI: funct7 is part of the immediate.
        funct7 = 7'b1111111;
        #1;
        if (alu_operation !== 4'd0 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "Negative ADDI failed");
        $display("Negative ADDI passed");

        // XORI
        funct7 = 7'b0000000;
        funct3 = 3'b100;
        #1;
        if (alu_operation !== 4'd4 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "XORI failed");
        $display("XORI passed");

        // ORI
        funct3 = 3'b110;
        #1;
        if (alu_operation !== 4'd3 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "ORI failed");
        $display("ORI passed");

        // ANDI
        funct3 = 3'b111;
        #1;
        if (alu_operation !== 4'd2 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "ANDI failed");
        $display("ANDI passed");

        // Unsupported opcode: control signals must return to their defaults.
        opcode = 7'b0000000;
        #1;
        if (alu_operation !== 4'd0 || immediate_type !== 3'd5 ||
            reg_write !== 1'b0 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b0)
            $fatal(1, "Unsupported opcode failed");
        $display("Unsupported opcode passed");

        // SLLI
        opcode = 7'b0010011;
        funct3 = 3'b001;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd5 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "SLLI failed");
        $display("SLLI passed");

        // SLTI (negative immediate)
        funct3 = 3'b010;
        funct7 = 7'b1111111;
        #1;
        if (alu_operation !== 4'd8 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "SLTI failed");
        $display("SLTI passed");

        // SLTIU
        funct3 = 3'b011;
        #1;
        if (alu_operation !== 4'd9 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "SLTIU failed");
        $display("SLTIU passed");

        // SRLI
        funct3 = 3'b101;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd6 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "SRLI failed");
        $display("SRLI passed");

        // SRAI: same funct3 as SRLI, different funct7.
        funct7 = 7'b0100000;
        #1;
        if (alu_operation !== 4'd7 || immediate_type !== 3'd0 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b1 || instruction_valid !== 1'b1)
            $fatal(1, "SRAI failed");
        $display("SRAI passed");

        // Unsupported right-shift encoding.
        funct7 = 7'b0000001;
        #1;
        if (reg_write !== 1'b0 || instruction_valid !== 1'b0)
            $fatal(1, "Invalid right shift failed");
        $display("Invalid right shift passed");

        // SLLI only accepts funct7 = 0000000.
        funct3 = 3'b001;
        funct7 = 7'b0100000;
        #1;
        if (reg_write !== 1'b0 || instruction_valid !== 1'b0)
            $fatal(1, "Invalid SLLI failed");
        $display("Invalid SLLI passed");

        // R-type ADD
        opcode = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd0 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "ADD failed");
        $display("ADD passed");

        // SUB uses the same funct3 as ADD.
        funct7 = 7'b0100000;
        #1;
        if (alu_operation !== 4'd1 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SUB failed");
        $display("SUB passed");

        // SLL
        funct3 = 3'b001;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd5 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SLL failed");
        $display("SLL passed");

        // SLT
        funct3 = 3'b010;
        #1;
        if (alu_operation !== 4'd8 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SLT failed");
        $display("SLT passed");

        // SLTU
        funct3 = 3'b011;
        #1;
        if (alu_operation !== 4'd9 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SLTU failed");
        $display("SLTU passed");

        // XOR
        funct3 = 3'b100;
        #1;
        if (alu_operation !== 4'd4 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "XOR failed");
        $display("XOR passed");

        // SRL
        funct3 = 3'b101;
        #1;
        if (alu_operation !== 4'd6 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SRL failed");
        $display("SRL passed");

        // SRA uses the same funct3 as SRL.
        funct7 = 7'b0100000;
        #1;
        if (alu_operation !== 4'd7 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "SRA failed");
        $display("SRA passed");

        // OR
        funct3 = 3'b110;
        funct7 = 7'b0000000;
        #1;
        if (alu_operation !== 4'd3 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "OR failed");
        $display("OR passed");

        // AND
        funct3 = 3'b111;
        #1;
        if (alu_operation !== 4'd2 || immediate_type !== 3'd5 ||
            reg_write !== 1'b1 || alu_src_imm !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "AND failed");
        $display("AND passed");

        // AND only accepts funct7 = 0000000.
        funct7 = 7'b0100000;
        #1;
        if (reg_write !== 1'b0 || instruction_valid !== 1'b0)
            $fatal(1, "Invalid AND failed");
        $display("Invalid AND passed");

        // funct7 = 0000001 selects an unsupported extension, not ADD.
        funct3 = 3'b000;
        funct7 = 7'b0000001;
        #1;
        if (reg_write !== 1'b0 || instruction_valid !== 1'b0)
            $fatal(1, "Unsupported R-type opcode failed");
        $display("Unsupported R-type opcode passed");

        opcode = 7'b1100011;
        funct7 = 7'b1111111;
        for (int encoding = 0; encoding < 8; encoding++) begin
            funct3 = encoding[2:0];
            #1;
            if (reg_write !== 1'b0 || immediate_type !== 3'd2 ||
                branch_enable !== (encoding != 2 && encoding != 3) ||
                instruction_valid !== branch_enable)
                $fatal(1, "Branch decode failed for funct3=%b", funct3);
        end

        opcode = 7'b0010011;
        #1;
        if (branch_enable !== 1'b0 || instruction_valid !== 1'b1)
            $fatal(1, "Branch enable did not clear after a branch");

        $display("All tests passed");
        $finish;
    end
endmodule
