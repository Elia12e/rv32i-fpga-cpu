module rv32i_immediate_b (
input logic [31:0] instruction,
output logic signed [31:0] immediate);

    logic [12:0] bits;
    assign bits[12] = instruction[31];
    assign bits[11] = instruction[7];
    assign bits[10:5] = instruction[30:25];
    assign bits[4:1] = instruction[11:8];
    assign bits[0] = 1'b0;
    assign immediate = {{19{bits[12]}}, bits};
endmodule