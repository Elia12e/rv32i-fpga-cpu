module rv32i_pc (
    input  logic        clk,
    input  logic        reset,
    input  logic        enable,
    input  logic [1:0]  next_pc_select,
    input  logic [31:0] branch_target,
    input  logic [31:0] jump_target,

    output logic [31:0] pc,
    output logic [31:0] pc_plus_4
);

    logic [31:0] next_pc;

    always_comb begin
        pc_plus_4 = pc + 32'd4;
        next_pc = pc_plus_4;
        case(next_pc_select)
            2'b00: next_pc = pc_plus_4;
            2'b01: next_pc = branch_target;
            2'b10: next_pc = jump_target;
            2'b11: next_pc = pc_plus_4;
            default: next_pc = pc_plus_4;
        endcase
    end
    always_ff @(posedge clk ) begin
        if (reset) begin
            pc <= 32'd0;
        end
        else begin
            if (enable) begin
                pc <= next_pc;
            end
        end
    end
endmodule