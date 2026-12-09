module rv32i_register_file_tb ();

logic        clk;

logic [4:0]  read_address_1;
logic [4:0]  read_address_2;
logic [31:0] read_data_1;
logic [31:0] read_data_2;

logic        write_enable;
logic [4:0]  write_address;
logic [31:0] write_data;

rv32i_register_file inst1 (clk, read_address_1, read_address_2, read_data_1, read_data_2, write_enable, write_address, write_data);

always #5 clk = ~clk;

initial begin
    clk = 1'b0;
    write_enable = 1'b0;
    write_address = 5'd0;
    write_data = 32'd0;
    read_address_1 = 5'd0;
    read_address_2 = 5'd0;

    #1;
    if (read_data_1 !== 32'd0 || read_data_2 !== 32'd0) 
        $fatal (1, "Test 1 failed");
    $display ("Test 1 passed");

    #1;
    read_address_1 = 5'd1;
    write_enable = 1'b1;
    write_address = 5'd1;
    write_data = 32'd10;

    @(posedge clk);
    #1;
    if (read_data_1 !== 32'd10)
        $fatal (1, "Test 2 failed");
    $display ("Test 2 passed");

    #1;
    read_address_2= 5'd2;
    write_address = 5'd2;
    write_data = 32'hFFFF_FFF9;

    @(posedge clk);
    #1;
    if (read_data_1 !== 32'd10 || read_data_2 !== 32'hFFFF_FFF9)
        $fatal (1, "Test 3 failed");
    $display ("Test 3 passed");
    
    #1;
    read_address_2 = 5'd0;
    write_address = 5'd0;
    write_data = 32'hDEAD_BEEF;

    @(posedge clk);
    #1;
    if (read_data_2 !== 32'd0)
        $fatal (1, "Test 4 failed");
    $display ("Test 4 passed");

    #1;
    read_address_1 = 5'd1;
    write_enable = 1'b0;
    write_address = 5'd0;
    write_data = 32'd50;

    @(posedge clk);
    #1;
    if (read_data_1 !== 32'd10)
        $fatal (1, "Test 5 failed");
    $display ("Test 5 passed");

    #1;
    read_address_1 = 5'd31;
    write_enable = 1'b1;
    write_address = 5'd31;
    write_data = 32'h1234_5678;

    @(posedge clk);
    #1;
    if (read_data_1 !== 32'h1234_5678)
        $fatal (1, "Test 6 failed");
    $display ("Test 6 passed");

    #1;
    read_address_1 = 5'd2;
    read_address_2 = 5'd2;
    write_address = 5'd2;
    write_data = 32'hFFFF_FFF9;

    @(posedge clk);
    #1;
    if (read_data_1 !== 32'hFFFF_FFF9 || read_data_2 !== 32'hFFFF_FFF9)
        $fatal (1, "Test 7 failed");
    $display ("Test 7 passed");

    #1;
    $display("All tests passed");
    $finish;

end
endmodule