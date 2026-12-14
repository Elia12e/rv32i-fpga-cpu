module rv32i_instruction_memory (
    input  logic [31:0] address,
    output logic [31:0] instruction);

    always_comb begin
        case(address)
            32'd0: instruction = 32'h00500093;
            32'd4: instruction = 32'h00308113;
            32'd8: instruction = 32'h002081B3;
            32'd12: instruction = 32'h00018213;
            default: instruction = 32'd0;
        endcase
    end
endmodule
