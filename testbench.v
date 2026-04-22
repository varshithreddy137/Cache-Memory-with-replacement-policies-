module tb;

reg clk;
reg [7:0] address;
reg [1:0] policy;

wire [7:0] data_out;
wire hit;
wire [7:0] hit_count;
wire [7:0] miss_count;

cache_memory uut(clk,address,policy,data_out,hit,hit_count,miss_count);

always #5 clk = ~clk;

initial begin
    clk = 0;
    address = 0;

    //policy = 2'b00;   // FIFO
    // policy = 2'b01; // LRU
    policy = 2'b10; // RANDOM

    $monitor("Policy=%b Addr=%d Hit=%b Data=%d Hits=%d Miss=%d",
              policy,address,hit,data_out,hit_count,miss_count);

    #10 address = 8'd1;
    #10 address = 8'd5;
    #10 address = 8'd1;
    #10 address = 8'd9;
    #10 address = 8'd5;
    #10 address = 8'd1;

    #10 $finish;
end

endmodule