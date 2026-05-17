// Full Associative Cache Implementation
//Design a fully associative cache from the below specifications
//Blocks = 1
//Associativity = 256
//Physical Address = 16 – bit
//Words Per Block = 4
//Word Size = 4 Bytes
module FullAssociativeCache #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32,
    parameter NUM_BLOCKS = 1,
    parameter ASSOCIATIVITY = 256,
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
    localparam TAG_BITS = ADDR_WIDTH - OFFSET_BITS;

    // Cache block structure
    typedef struct packed {
        logic valid;
        logic [TAG_BITS-1:0] tag;
        logic [DATA_WIDTH-1:0] data [WORDS_PER_BLOCK];
    } cache_block_t;

    // Cache memory (fully associative)
    cache_block_t cache [ASSOCIATIVITY];

    // Extract tag and offset from the address
    wire [TAG_BITS-1:0] tag = addr[ADDR_WIDTH - 1 : OFFSET_BITS];
    wire [OFFSET_BITS-1:0] offset = addr[OFFSET_BITS - 1 : 0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset cache blocks
            for (int i = 0; i < ASSOCIATIVITY; i++) begin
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
                // Write operation (fully associative)
                integer i;
                hit <= 0;
                for (i = 0; i < ASSOCIATIVITY; i++) begin
                    if (cache[i].valid && cache[i].tag == tag) begin
                        cache[i].data[offset / (DATA_WIDTH / 8)] <= data_in;
                        hit <= 1;
                        break;
                    end else if (!cache[i].valid) begin
                        cache[i].valid <= 1;
                        cache[i].tag <= tag;
                        cache[i].data[offset / (DATA_WIDTH / 8)] <= data_in;
                        hit <= 1;
                        break;
                    end
                end
            end else begin
                // Read operation (fully associative)
                integer i;
                hit <= 0;
                for (i = 0; i < ASSOCIATIVITY; i++) begin
                    if (cache[i].valid && cache[i].tag == tag) begin
                        data_out <= cache[i].data[offset / (DATA_WIDTH / 8)];
                        hit <= 1;
                        break;
                    end
                end
                if (!hit) begin
                    data_out <= 0;
                end
            end
        end
    end
endmodule