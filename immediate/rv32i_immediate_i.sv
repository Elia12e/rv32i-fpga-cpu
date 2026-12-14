module rv32i_immediate_i (
    input  logic [31:0] instruction,
    output logic signed [31:0] immediate
);

    logic [11:0] bits;
    assign bits = instruction[31:20];
    assign immediate = {{20{bits[11]}}, bits};

endmodule