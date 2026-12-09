`timescale 1ns/1ps

module rv32i_immediate_b_tb ();

    logic [31:0] instruction;
    logic signed [31:0] immediate;

    rv32i_immediate_b inst1 (instruction, immediate);

    initial begin

        instruction = 32'h0020_8463;

    #1;
        if ( immediate !== 32'sd8)
            $fatal (1, "Positive failed");

    #1;
        instruction = 32'hFE20_8CE3;
    #1;
        if (immediate !== -32'sd8)
            $fatal(1, "Expected -8, got %0d (hex %h)",
           immediate, immediate);
    $display("Both B-type tests passed");
    $finish;

    end
endmodule