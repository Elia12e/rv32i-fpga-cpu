module rv32i_immediate_generator (
    input  logic [31:0] instruction,
    input  logic [2:0]  immediate_type,
    output logic signed [31:0] immediate
);

localparam logic [2:0]
    IMM_I = 3'd0,
    IMM_S = 3'd1,
    IMM_B = 3'd2,
    IMM_U = 3'd3,
    IMM_J = 3'd4,
    IMM_R = 3'd5;

    always_comb begin
        case (immediate_type)
            3'd0: immediate = {{20{instruction[31]}}, instruction[31:20]};
            // S-type: join both immediate fields and sign-extend to 32 bits.
            3'd1: immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            // REVIEW ERROR (B): The sign comes from bit 31, not bit 30.
            // Other immediate fields and the final zero bit are missing.
            // This concatenation is only 31 bits; assignment pads the top with 0.
            3'd2: immediate = {{29{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            // REVIEW ERROR (U): Keep the full 20-bit upper immediate field
            // and place 12 zeros at the bottom. This expression is only 23 bits,
            // so assignment pads the top with zeros instead of preserving the sign.
            3'd3: begin  // U-type
                immediate = {instruction[31:12], 12'b0};
            end
            3'd4: immediate = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};
            default: immediate = 32'sd0;
        endcase
    end

endmodule
