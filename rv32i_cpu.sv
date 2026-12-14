module rv32i_cpu (
    input logic clk,
    input logic reset,

    output logic [31:0] pc,
    output logic [31:0] instruction,
    output logic [31:0] alu_result,
    output logic instruction_valid
);

    logic [6:0] opcode, funct7;
    logic [4:0] rs1, rs2, rd;
    logic [2:0] funct3, immediate_type;
    logic [3:0] alu_operation;
    logic reg_write, alu_src_imm, zero;

    logic [31:0] pc_plus_4;
    logic [31:0] read_data_1, read_data_2;
    logic [31:0] immediate, operand_b;

    rv32i_pc pc_unit (
        .clk(clk),
        .reset(reset),
        .enable(instruction_valid),
        .next_pc_select(2'b00),
        .branch_target(32'd0),
        .jump_target(32'd0),
        .pc(pc),
        .pc_plus_4(pc_plus_4)
    );

    rv32i_instruction_memory imem (
        .address(pc),
        .instruction(instruction)
    );

    rv32i_instruction_fields fields (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7)
    );

    rv32i_control_unit control (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .alu_src_imm(alu_src_imm),
        .alu_operation(alu_operation),
        .immediate_type(immediate_type),
        .instruction_valid(instruction_valid)
    );

    rv32i_immediate_generator imm (
        .instruction(instruction),
        .immediate_type(immediate_type),
        .immediate(immediate)
    );

    rv32i_register_file regfile (
        .clk(clk),
        .read_address_1(rs1),
        .read_address_2(rs2),
        .read_data_1(read_data_1),
        .read_data_2(read_data_2),
        .write_enable(reg_write && instruction_valid && !reset),
        .write_address(rd),
        .write_data(alu_result)
    );

    assign operand_b = alu_src_imm ? immediate : read_data_2;

    rv32i_alu alu (
        .operand_a(read_data_1),
        .operand_b(operand_b),
        .alu_operation(alu_operation),
        .result(alu_result),
        .zero(zero)
    );

endmodule
