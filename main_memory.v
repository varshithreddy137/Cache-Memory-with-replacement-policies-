module main_memory(
    input [7:0] address,
    output reg [7:0] data
);

reg [7:0] memory [0:255];
integer i;

initial begin
    for(i=0; i<256; i=i+1)
        memory[i] = i + 10;
end

always @(*) begin
    data = memory[address];
end

endmodule