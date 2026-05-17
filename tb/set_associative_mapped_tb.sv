// Set Associative Mapped Cache Testbench
`timescale 1ns/1ps
module set_associative_mapped_tb;

    // Parameters
    parameter BLOCKS = 128;
    parameter ASSOCIATIVITY = 2;
    parameter ADDRESS_WIDTH = 16;
    parameter WORDS_PER_BLOCK = 4;
    parameter WORD_SIZE = 4;

    // Testbench signals
    logic clk;
    logic rst;
    logic [ADDRESS_WIDTH-1:0] address;
    logic [WORD_SIZE-1:0] data_in;
    logic write_enable;
    logic [WORD_SIZE-1:0] data_out;
    logic hit;

    // Instantiate the Set Associative Mapped Cache
    set_associative_mapped_cache #(
        .BLOCKS(BLOCKS),
        .ASSOCIATIVITY(ASSOCIATIVITY),
        .ADDRESS_WIDTH(ADDRESS_WIDTH),
        .WORDS_PER_BLOCK(WORDS_PER_BLOCK),
        .WORD_SIZE(WORD_SIZE)
    ) cache (
        .clk(clk),
        .rst(rst),
        .address(address),
        .data_in(data_in),
        .write_enable(write_enable),
        .data_out(data_out),
        .hit(hit)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns clock period
    end

    // Test sequence
    initial begin
        // Reset the cache
        rst = 1;
        #10 rst = 0;

        // Test case 1: Write to cache and read back (hit)
        address = 16'h0000; // Address for block 0, set 0
        data_in = 32'hDEADBEEF; // Data to write
        write_enable = 1; // Enable write
        #10; // Wait for write to complete

        write_enable = 0; // Disable write
        #10; // Wait for read to complete

        if (data_out == 32'hDEADBEEF && hit) begin
            $display("Test Case 1 Passed: Write and Read Hit");
        end else begin
            $display("Test Case 1 Failed: Write and Read Hit");
        end
    end
endmodule