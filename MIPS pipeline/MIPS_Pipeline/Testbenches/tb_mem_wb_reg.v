`timescale 1ns/1ps

module tb_mem_wb_reg;

    reg clk;

    reg [31:0] instrM;

    reg regwriteM;
    reg memtoregM;

    reg [31:0] aluoutM;
    reg [31:0] readdata;

    reg [4:0] writeregM;

    wire regwriteW;
    wire memtoregW;

    wire [31:0] aluoutW;
    wire [31:0] readdataW;

    wire [4:0] writeregW;

    wire [31:0] instrW;

    mem_wb_reg DUT(
        .clk(clk),
        .instrM(instrM),
        .regwriteM(regwriteM),
        .memtoregM(memtoregM),
        .aluoutM(aluoutM),
        .readdata(readdata),
        .writeregM(writeregM),
        .regwriteW(regwriteW),
        .memtoregW(memtoregW),
        .aluoutW(aluoutW),
        .readdataW(readdataW),
        .writeregW(writeregW),
        .instrW(instrW)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;

        instrM = 32'h8C090000;

        regwriteM = 1;
        memtoregM = 1;

        aluoutM = 32'h00000020;
        readdata = 32'hABCDEF12;

        writeregM = 5'd9;

        $display("\n--- MEM_WB REGISTER TEST ---");

        // Test 1: Load instruction
        @(posedge clk);
        #1;

        if (regwriteW === 1'b1 &&
            memtoregW === 1'b1 &&
            aluoutW === 32'h00000020 &&
            readdataW === 32'hABCDEF12 &&
            writeregW === 5'd9 &&
            instrW === 32'h8C090000)
            $display("PASS: Memory-to-Writeback transfer");
        else
            $display("FAIL: Memory-to-Writeback transfer");

        // Test 2: ALU instruction
        @(negedge clk);

        instrM = 32'h01095020;

        regwriteM = 1;
        memtoregM = 0;

        aluoutM = 32'h00000033;
        readdata = 32'h00000000;

        writeregM = 5'd10;

        @(posedge clk);
        #1;

        if (regwriteW === 1'b1 &&
            memtoregW === 1'b0 &&
            aluoutW === 32'h00000033 &&
            writeregW === 5'd10 &&
            instrW === 32'h01095020)
            $display("PASS: ALU result transfer");
        else
            $display("FAIL: ALU result transfer");

        $display("--- MEM_WB TEST COMPLETE ---\n");

        $finish;
    end

endmodule