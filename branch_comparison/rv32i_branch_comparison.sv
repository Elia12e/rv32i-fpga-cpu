module rv32i_branch_comparison (
    input  logic [31:0] rs1_data,
    input  logic [31:0] rs2_data,
    input  logic [2:0]  funct3,
    output logic        branch_condition
);
    localparam logic [2:0]
        BEQ  = 3'b000,
        BNE  = 3'b001,
        BLT  = 3'b100,
        BGE  = 3'b101,
        BLTU = 3'b110,
        BGEU = 3'b111;

    always_comb begin
        case (funct3)
            BEQ:  branch_condition = rs1_data == rs2_data;
            BNE:  branch_condition = rs1_data != rs2_data;
            BLT:  branch_condition = $signed(rs1_data) < $signed(rs2_data);
            BGE:  branch_condition = $signed(rs1_data) >= $signed(rs2_data);
            BLTU: branch_condition = rs1_data < rs2_data;
            BGEU: branch_condition = rs1_data >= rs2_data;
            default: branch_condition = 1'b0;
        endcase
    end
endmodule
