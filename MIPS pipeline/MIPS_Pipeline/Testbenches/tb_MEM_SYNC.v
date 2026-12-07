`timescale 1ns/1ps

module tb_MEM_SYNC;

    reg clk;
    reg mem_write;

    reg [31:0] addr;
    reg [31:0] writedata;

    wire [31:0] readdata;

    MEM_SYNC #(
        .RAM_SIZE(256)
    ) DUT (
        .clk(clk),
        .mem_write(mem_write),
        .addr(addr),
        .writedata(writedata),
        .readdata(readdata)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        mem_write = 0;
        addr = 0;
        writedata = 0;

        $display("\n--- SYNCHRONOUS MEMORY TEST ---");

        // Test 1: Read initial memory location 0
        #2;
        addr = 32'h00000000;

        #2;

        if (readdata === 32'h20080001)
            $display("PASS: Initial memory read at address 0");
        else
            $display("FAIL: Expected 20080001, got %h", readdata);

        // Test 2: Read memory location 1
        addr = 32'h00000004;

        #2;

        if (readdata === 32'h20120002)
            $display("PASS: Initial memory read at address 4");
        else
            $display("FAIL: Expected 20120002, got %h", readdata);

        // Test 3: Write data to memory location 8
        @(negedge clk);
        addr = 32'h00000020;       // Word index 8
        writedata = 32'hDEADBEEF;
        mem_write = 1;

        @(posedge clk);
        #1;

        mem_write = 0;

        // Test 4: Read back written data
        #1;

        if (readdata === 32'hDEADBEEF)
            $display("PASS: Memory write and readback");
        else
            $display("FAIL: Expected DEADBEEF, got %h", readdata);

        // Test 5: Write disabled
        @(negedge clk);
        addr = 32'h00000020;
        writedata = 32'hFFFFFFFF;
        mem_write = 0;

        @(posedge clk);
        #1;

        if (readdata === 32'hDEADBEEF)
            $display("PASS: Memory unchanged when write disabled");
        else
            $display("FAIL: Memory changed unexpectedly: %h", readdata);

        $display("--- SYNCHRONOUS MEMORY TEST COMPLETE ---\n");
        $finish;
    end

endmodule