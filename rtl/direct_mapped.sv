// Direct Mapped Cache Implementation
//Design a direct mapped cache from the below specifications
//Blocks = 256
//Physical Address = 16 – bit
//Words Per Block = 4
//Word Size = 4 Bytes
module DirectMappedCache #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32,
    parameter NUM_BLOCKS = 256,
    parameter WORDS_PER_BLOCK = 4
) (
    input logic clk,
    input logic rst,
    input logic [ADDR_WIDTH-1:0] addr,
    input logic [DATA_WIDTH-1:0] data_in,
    input logic write_en,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic hit
);

    localparam BLOCK_SIZE = WORDS_PER_BLOCK * (DATA_WIDTH / 8); // Block size in bytes
    localparam OFFSET_BITS = $clog2(BLOCK_SIZE);
    localparam INDEX_BITS = $clog2(NUM_BLOCKS);
    localparam TAG_BITS = ADDR_WIDTH - OFFSET_BITS - INDEX_BITS;

    // Cache block structure
    typedef struct packed {
        logic valid;
        logic [TAG_BITS-1:0] tag;
        logic [DATA_WIDTH-1:0] data [WORDS_PER_BLOCK];
    } cache_block_t;

    // Cache memory
    cache_block_t cache [NUM_BLOCKS];

    // Extract tag, index, and offset from the address
    wire [TAG_BITS-1:0] tag = addr[ADDR_WIDTH - 1 : ADDR_WIDTH - TAG_BITS];
    wire [INDEX_BITS-1:0] index = addr[ADDR_WIDTH - TAG_BITS - 1 : OFFSET_BITS];
    wire [OFFSET_BITS-1:0] offset = addr[OFFSET_BITS - 1 : 0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset cache blocks
            for (int i = 0; i < NUM_BLOCKS; i++) begin
                cache[i].valid <= 0;
                cache[i].tag <= 0;
                for (int j = 0; j < WORDS_PER_BLOCK; j++) begin
                    cache[i].data[j] <= 0;
                end
            end
            data_out <= 0;
            hit <= 0;
        end else begin
            if (write_en) begin
                // Write operation
                cache[index].valid <= 1;
                cache[index].tag <= tag;
                cache[index].data[offset / (DATA_WIDTH / 8)] <= data_in;
                hit <= (cache[index].valid && cache[index].tag == tag) ? 1 : 0;
            end else begin
                // Read operation
                if (cache[index].valid && cache[index].tag == tag) begin
                    data_out <= cache[index].data[offset / (DATA_WIDTH / 8)];
                    hit <= 1;
                end else begin
                    data_out <= 0;
                    hit <= 0;
                end
            end
        end
    end
endmodule