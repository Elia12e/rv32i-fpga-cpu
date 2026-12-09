module rv32i_alu (
    input  logic signed [31:0] operand_a,
    input  logic signed [31:0] operand_b,
    input  logic        [3:0]  alu_operation,

    output logic        [31:0] result,
    output logic               zero
);

    localparam  logic [3:0] ALU_ADD = 4'b0000;
    localparam  logic [3:0] ALU_SUB = 4'b0001;
    localparam  logic [3:0] ALU_AND = 4'b0010;
    localparam  logic [3:0] ALU_OR = 4'b0011;
    localparam  logic [3:0] ALU_XOR = 4'b0100;
    localparam  logic [3:0] ALU_SLL = 4'b0101;
    localparam  logic [3:0] ALU_SRL = 4'b0110;
    localparam  logic [3:0] ALU_SRA = 4'b0111;
    localparam  logic [3:0] ALU_SLT = 4'b1000;
    localparam  logic [3:0] ALU_SLTU = 4'b1001;

    always_comb begin 
        result = 32'd0;

        case (alu_operation)
            ALU_ADD: result = operand_a + operand_b;
            ALU_SUB: result = operand_a - operand_b;
            ALU_AND: result = operand_a & operand_b;
            ALU_OR: result = operand_a | operand_b;
            ALU_XOR: result = operand_a ^ operand_b;
            ALU_SLL: result = operand_a << operand_b[4:0];
            ALU_SRL: result = operand_a >> operand_b[4:0];
            ALU_SRA: result = operand_a >>> operand_b[4:0];
            ALU_SLT: result = (operand_a < operand_b) ? 32'd1 : 32'd0;
            ALU_SLTU: result = ($unsigned(operand_a) < $unsigned(operand_b)) ? 32'd1 : 32'd0;
        endcase
    end

assign zero = (result == 32'd0);

endmodule