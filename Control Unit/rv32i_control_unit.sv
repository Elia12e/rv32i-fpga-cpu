module rv32i_control_unit (
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic [6:0] funct7,

    output logic       reg_write,
    output logic       alu_src_imm,
    output logic [3:0] alu_operation,
    output logic [2:0] immediate_type,
    output logic       instruction_valid,
    output logic       branch_enable
);
    localparam logic [2:0]
    ADD =  3'b000,
    SLL = 3'b001,
    SLT = 3'b010,
    SLTU = 3'b011,
    XOR = 3'b100,
    SRLA = 3'b101,
    OR = 3'b110,
    AND =  3'b111;

   localparam logic [6:0]
    OP_R      = 7'b0110011,  // Register arithmetic
    OP_I      = 7'b0010011,  // Immediate arithmetic
    OP_LOAD   = 7'b0000011,  // Load from memory
    OP_STORE  = 7'b0100011,  // Store to memory
    OP_BRANCH = 7'b1100011,  // Conditional branch
    OP_LUI    = 7'b0110111,  // Load upper immediate
    OP_AUIPC  = 7'b0010111,  // Add upper immediate to PC
    OP_JAL    = 7'b1101111,  // Jump and link
    OP_JALR   = 7'b1100111,  // Jump and link register
    OP_FENCE  = 7'b0001111,  // Memory ordering
    OP_SYSTEM = 7'b1110011;  // System instructions

    localparam logic [6:0]
    SRL = 7'b0000000,
    SRA = 7'b0100000;

    always_comb begin
        reg_write = 1'b0;
        alu_src_imm = 1'b0;
        alu_operation = 4'd0;
        immediate_type = 3'd5;
        instruction_valid = 1'b0;
        branch_enable = 1'b0;

        case(opcode)
            OP_R: begin
                immediate_type = 3'd5;
                alu_src_imm = 1'b0;
                instruction_valid = (funct7 == 7'd0) ||
                (funct7 == 7'b0100000 &&
                (funct3 == 3'b000 || funct3 == 3'b101));

                reg_write = instruction_valid;
                case(funct3)
                    3'b000: begin
                        case(funct7)
                            7'd0:
                               alu_operation = 4'd0;
                            7'b0100000: alu_operation = 4'd1;
                        endcase
                    end
                    3'b001: begin
                        if (funct7 == 7'd0) begin
                         alu_operation = 4'd5;
                        end
                    end
                    3'b010: begin
                        if (funct7 == 7'd0) begin
                            alu_operation = 4'd8;
                        end
                    end
                    3'b011: begin
                        if (funct7 == 7'd0) begin
                            alu_operation = 4'd9;
                        end
                    end
                    XOR: begin
                        if (funct7 == 7'b0000000) begin
                            alu_operation = 4'd4;
                        end
                    end
                    3'b101: begin
                        case(funct7)
                            7'd0: alu_operation = 4'd6;
                            7'b0100000: alu_operation = 4'd7;
                        endcase
                    end
                    3'b110: begin
                        if (funct7 == 7'd0) begin
                            alu_operation = 4'd3;
                        end
                    end
                    3'b111: begin
                        if (funct7 == 7'd0) begin
                            alu_operation = 4'd2;
                        end
                    end
                endcase
            end
            OP_I: begin
                immediate_type = 3'd0;
                case(funct3)
                    ADD: begin
                         alu_operation = 4'd0;
                         reg_write = 1'b1;
                         alu_src_imm = 1'b1;
                         instruction_valid = 1'b1;
                    end
                    XOR: begin
                         alu_operation = 4'd4;
                         reg_write = 1'b1;
                         alu_src_imm = 1'b1;
                         instruction_valid = 1'b1;
                    end
                    OR: begin
                         alu_operation = 4'd3;
                         reg_write = 1'b1;
                         alu_src_imm = 1'b1;
                         instruction_valid = 1'b1;
                    end
                    AND: begin
                         alu_operation = 4'd2;
                         reg_write = 1'b1;
                         alu_src_imm = 1'b1;
                         instruction_valid = 1'b1;
                    end
                    SLL: begin
                        if (funct7 == 7'b0000000) begin
                            alu_operation = 4'd5;
                            reg_write         = 1'b1;
                            alu_src_imm       = 1'b1;
                            instruction_valid = 1'b1;
                        end
                    end
                    SLT: begin
                        alu_operation = 4'd8;
                        reg_write         = 1'b1;
                        alu_src_imm       = 1'b1;
                        instruction_valid = 1'b1;
                    end
                    SLTU: begin
                        alu_operation = 4'd9;
                        reg_write = 1'b1;
                        alu_src_imm = 1'b1;
                        instruction_valid = 1'b1;
                    end
                    SRLA: begin
                        case(funct7)
                            SRL: begin
                                alu_operation = 4'd6;
                                reg_write = 1'b1;
                                alu_src_imm = 1'b1;
                                instruction_valid = 1'b1;
                            end
                            SRA: begin
                                alu_operation = 4'd7;
                                reg_write = 1'b1;
                                alu_src_imm = 1'b1;
                                instruction_valid = 1'b1;
                            end
                        endcase
                    end
                endcase
            end
            OP_LOAD: immediate_type = 3'd0;
            OP_STORE: immediate_type = 3'd1;
            OP_BRANCH: begin
                immediate_type = 3'd2;
                case (funct3)
                    3'd0, 3'd1, 3'd4, 3'd5, 3'd6, 3'd7: begin
                        branch_enable = 1'b1;
                        instruction_valid = 1'b1;
                    end
                    default: begin
                        branch_enable = 1'b0;
                        instruction_valid = 1'b0;
                    end
                endcase
            end
            OP_LUI: immediate_type = 3'd3;
            OP_AUIPC: immediate_type = 3'd3;
            OP_JAL: immediate_type = 3'd4;
            OP_JALR: immediate_type = 3'd0;
        endcase
        /*case(funct3)
            ADD: alu_operation = 4'd0;
            XOR: alu_operation = 4'd4;
            OR: alu_operation = 4'd3;
            AND: alu_operation = 4'd2;
        endcase */
    end


endmodule
