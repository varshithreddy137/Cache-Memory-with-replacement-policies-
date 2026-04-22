module cache_memory(
    input clk,
    input [7:0] address,
    input [1:0] policy,          // 00=FIFO, 01=LRU, 10=RANDOM
    output reg [7:0] data_out,
    output reg hit,
    output reg [7:0] hit_count,
    output reg [7:0] miss_count
);

reg valid [0:1][0:1];
reg [6:0] tag   [0:1][0:1];
reg [7:0] data  [0:1][0:1];

reg fifo_ptr [0:1];
reg lru_bit  [0:1];
reg rand_ptr [0:1];

integer i,j;

wire set_index;
wire [6:0] addr_tag;
wire [7:0] mem_data;

assign set_index = address[0];
assign addr_tag  = address[7:1];

main_memory mem1(address, mem_data);

initial begin
    hit_count  = 0;
    miss_count = 0;

    for(i=0;i<2;i=i+1) begin
        fifo_ptr[i] = 0;
        lru_bit[i]  = 0;
        rand_ptr[i] = 0;

        for(j=0;j<2;j=j+1) begin
            valid[i][j] = 0;
            tag[i][j]   = 0;
            data[i][j]  = 0;
        end
    end
end

always @(posedge clk) begin

    // HIT WAY 0
    if(valid[set_index][0] && tag[set_index][0] == addr_tag) begin
        hit = 1;
        hit_count = hit_count + 1;
        data_out = data[set_index][0];
        lru_bit[set_index] = 1;   // way0 used recently
    end

    // HIT WAY 1
    else if(valid[set_index][1] && tag[set_index][1] == addr_tag) begin
        hit = 1;
        hit_count = hit_count + 1;
        data_out = data[set_index][1];
        lru_bit[set_index] = 0;   // way1 used recently
    end

    // MISS
    else begin
        hit = 0;
        miss_count = miss_count + 1;

        // Empty way0
        if(!valid[set_index][0]) begin
            valid[set_index][0] = 1;
            tag[set_index][0]   = addr_tag;
            data[set_index][0]  = mem_data;
            data_out = mem_data;
            lru_bit[set_index] = 1;
        end

        // Empty way1
        else if(!valid[set_index][1]) begin
            valid[set_index][1] = 1;
            tag[set_index][1]   = addr_tag;
            data[set_index][1]  = mem_data;
            data_out = mem_data;
            lru_bit[set_index] = 0;
        end

        // FULL SET -> Replacement
        else begin

            case(policy)

                // FIFO
                2'b00: begin
                    valid[set_index][fifo_ptr[set_index]] = 1;
                    tag[set_index][fifo_ptr[set_index]]   = addr_tag;
                    data[set_index][fifo_ptr[set_index]]  = mem_data;
                    data_out = mem_data;
                    fifo_ptr[set_index] = ~fifo_ptr[set_index];
                end

                // LRU
                2'b01: begin
                    if(lru_bit[set_index] == 0) begin
                        valid[set_index][0] = 1;
                        tag[set_index][0]   = addr_tag;
                        data[set_index][0]  = mem_data;
                        lru_bit[set_index] = 1;
                    end
                    else begin
                        valid[set_index][1] = 1;
                        tag[set_index][1]   = addr_tag;
                        data[set_index][1]  = mem_data;
                        lru_bit[set_index] = 0;
                    end
                    data_out = mem_data;
                end

                // RANDOM
                2'b10: begin
                    valid[set_index][rand_ptr[set_index]] = 1;
                    tag[set_index][rand_ptr[set_index]]   = addr_tag;
                    data[set_index][rand_ptr[set_index]]  = mem_data;
                    data_out = mem_data;
                    rand_ptr[set_index] = ~rand_ptr[set_index];
                end

                default: begin
                    data_out = mem_data;
                end

            endcase
        end
    end
end

endmodule