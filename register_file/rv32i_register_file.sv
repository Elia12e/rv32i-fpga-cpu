module rv32i_register_file (
    input  logic        clk,

    input  logic [4:0]  read_address_1,
    input  logic [4:0]  read_address_2,
    output logic [31:0] read_data_1,
    output logic [31:0] read_data_2,

    input  logic        write_enable,
    input  logic [4:0]  write_address,
    input  logic [31:0] write_data
);

    logic [31:0] registers [0:31];

    assign read_data_1 = ((read_address_1 == 5'd0) ? 32'd0 : registers[read_address_1]);
    assign read_data_2 = ((read_address_2 == 5'd0) ? 32'd0 : registers[read_address_2]);


    always_ff @(posedge clk) begin
        if (write_enable && write_address != 5'd0) begin
            registers[write_address] <= write_data;
        end
    end

endmodule