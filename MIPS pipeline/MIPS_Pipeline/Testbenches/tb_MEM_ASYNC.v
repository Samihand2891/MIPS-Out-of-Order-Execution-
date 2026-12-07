`timescale 1ns/1ps

module tb_MEM_ASYNC;

    reg clk;
    reg [7:0] addr;

    wire [31:0] instructions;

    MEM_ASYNC #(
        .RAM_SIZE(256)
    ) DUT (
        .clk(clk),
        .addr(addr),
        .instructions(instructions)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        addr = 0;

        $display("\n--- ASYNCHRONOUS INSTRUCTION MEMORY TEST ---");

        // Test 1: Fetch instruction at address 0
        #2;
        addr = 8'd0;

        #2;

        if (instructions === 32'h20080001)
            $display("PASS: Instruction 0 fetched correctly");
        else
            $display("FAIL: Expected 20080001, got %h", instructions);

        // Test 2: Fetch instruction at address 1
        addr = 8'd1;

        #2;

        if (instructions === 32'h20120002)
            $display("PASS: Instruction 1 fetched correctly");
        else
            $display("FAIL: Expected 20120002, got %h", instructions);

        // Test 3: Fetch instruction at address 2
        addr = 8'd2;

        #2;

        if (instructions === 32'h02484822)
            $display("PASS: Instruction 2 fetched correctly");
        else
            $display("FAIL: Expected 02484822, got %h", instructions);

        // Test 4: Fetch instruction at address 13
        addr = 8'd13;

        #2;

        if (instructions === 32'h0271A020)
            $display("PASS: Instruction 13 fetched correctly");
        else
            $display("FAIL: Expected 0271A020, got %h", instructions);

        $display("--- ASYNCHRONOUS INSTRUCTION MEMORY TEST COMPLETE ---\n");
        $finish;
    end

endmodule