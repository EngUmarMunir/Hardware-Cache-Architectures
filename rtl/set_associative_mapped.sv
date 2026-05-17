// Set-Associative Mapped Cache Implementation
module set_associative_mapped_cache #(
    parameter BLOCKS = 128,
    parameter ASSOCIATIVITY = 2,
    parameter ADDRESS_WIDTH = 16,
    parameter WORDS_PER_BLOCK = 4,
    parameter WORD_SIZE = 4
)(
    input logic clk,
    input logic rst,
    input logic [ADDRESS_WIDTH-1:0] address,
    input logic [WORD_SIZE-1:0] data_in,
    input logic write_enable,
    output logic [WORD_SIZE-1:0] data_out,
    output logic hit
);

    // Calculate the number of sets and index bits
    localparam NUM_SETS = BLOCKS / ASSOCIATIVITY;
    localparam INDEX_BITS = $clog2(NUM_SETS);
    localparam OFFSET_BITS = $clog2(WORDS_PER_BLOCK);
    localparam TAG_BITS = ADDRESS_WIDTH - INDEX_BITS - OFFSET_BITS;

    // Cache line structure
    typedef struct {
        logic valid;
        logic [TAG_BITS-1:0] tag;
        logic [WORDS_PER_BLOCK*WORD_SIZE-1:0] data; // Data for the block
    } cache_line_t;

    // Cache memory
    cache_line_t cache [0:NUM_SETS-1][0:ASSOCIATIVITY-1];
    // Extract index, tag, and offset from the address
    logic [INDEX_BITS-1:0] index = address[OFFSET_BITS + INDEX_BITS - 1:OFFSET_BITS];
    logic [TAG_BITS-1:0] tag = address[ADDRESS_WIDTH-1:OFFSET_BITS + INDEX_BITS];
    logic [OFFSET_BITS-1:0] offset = address[OFFSET_BITS-1:0];
    logic [WORD_SIZE-1:0] data_out;
    logic hit;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset cache lines
            for (int i = 0; i < NUM_SETS; i++) begin
                for (int j = 0; j < ASSOCIATIVITY; j++) begin
                    cache[i][j].valid <= 0;
                    cache[i][j].tag <= 0;
                    cache[i][j].data <= 0;
                end
            end
            hit <= 0;
        end else begin
            hit <= 0; // Default to miss
            for (int j = 0; j < ASSOCIATIVITY; j++) begin
                if (cache[index][j].valid && cache[index][j].tag == tag) begin
                    hit <= 1; // Cache hit
                    if (write_enable) begin
                        // Write data to the block
                        cache[index][j].data[offset*WORD_SIZE +: WORD_SIZE] <= data_in;
                    end else begin
                        // Read data from the block
                        data_out <= cache[index][j].data[offset*WORD_SIZE +: WORD_SIZE];
                    end
                end
            end

            if (!hit && write_enable) begin
                // Cache miss and write operation, need to evict a block if necessary
                int evict_index = 0; // Simple eviction policy (e.g., LRU or random)
                for (int j = 0; j < ASSOCIATIVITY; j++) begin
                    if (!cache[index][j].valid) begin
                        evict_index = j;
                        break;
                    end
                end

                // Evict the block and write new data
                cache[index][evict_index].valid <= 1;
                cache[index][evict_index].tag <= tag;
                cache[index][evict_index].data[offset*WORD_SIZE +: WORD_SIZE] <= data_in;
            end
        end
    end
endmodule
