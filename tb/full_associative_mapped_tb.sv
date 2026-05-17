// Full Associative Mapped Cache Testbench
`timescale 1ns/1ps
module full_associative_mapped_tb;

    // Parameters
    parameter ADDR_WIDTH = 16;
    parameter DATA_WIDTH = 32;
    parameter NUM_BLOCKS = 1;
    parameter ASSOCIATIVITY = 256;
    parameter WORDS_PER_BLOCK = 4;

    // Testbench signals
    logic clk;
    logic rst;
    logic [ADDR_WIDTH-1:0] addr;
    logic [DATA_WIDTH-1:0] data_in;
    logic write_en;
    logic [DATA_WIDTH-1:0] data_out;
    logic hit;

    // Instantiate the Full Associative Cache
    FullAssociativeCache #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .NUM_BLOCKS(NUM_BLOCKS),
        .ASSOCIATIVITY(ASSOCIATIVITY),
        .WORDS_PER_BLOCK(WORDS_PER_BLOCK)
    ) cache (
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .data_in(data_in),
        .write_en(write_en),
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
        addr = 16'h0000; // Address for block 0
        data_in = 32'hDEADBEEF; // Data to write
        write_en = 1; // Enable write
        #10; // Wait for write to complete

        write_en = 0; // Disable write
        #10; // Wait for read to complete

        if (data_out == 32'hDEADBEEF && hit) begin
            $display("Test Case 1 Passed: Write and Read Hit");
        end else begin
            $display("Test Case 1 Failed: Write and Read Hit");
        end

        // Test case 2: Read from a different block (miss)
        addr = 16'h0100; // Address for block 1
        #10; // Wait for read to complete

        if (data_out == 0 && !hit) begin
            $display("Test Case 2 Passed: Read Miss");
        end else begin
            $display("Test Case 2 Failed: Read Miss");
        end
    end
endmodule