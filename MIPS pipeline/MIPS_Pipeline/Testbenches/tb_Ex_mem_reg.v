`timescale 1ns/1ps

module tb_Ex_mem_reg;

    reg clk;

    reg [31:0] instrE;

    reg regwriteE;
    reg memtoregE;
    reg memwriteE;

    reg [31:0] aluout;
    reg [31:0] writedataE;

    reg [4:0] writeregE;

    wire regwriteM;
    wire memtoregM;
    wire memwriteM;

    wire [31:0] aluoutM;
    wire [31:0] writedataM;

    wire [4:0] writeregM;

    wire [31:0] instrM;

    Ex_mem_reg DUT(
        .clk(clk),
        .instrE(instrE),
        .regwriteE(regwriteE),
        .memtoregE(memtoregE),
        .memwriteE(memwriteE),
        .aluout(aluout),
        .writedataE(writedataE),
        .writeregE(writeregE),
        .regwriteM(regwriteM),
        .memtoregM(memtoregM),
        .memwriteM(memwriteM),
        .aluoutM(aluoutM),
        .writedataM(writedataM),
        .writeregM(writeregM),
        .instrM(instrM)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;

        instrE = 32'h8C090000;

        regwriteE = 1;
        memtoregE = 1;
        memwriteE = 0;

        aluout = 32'h00000020;
        writedataE = 32'h12345678;

        writeregE = 5'd9;

        $display("\n--- EX_MEM REGISTER TEST ---");

        // Test 1: Normal transfer
        @(posedge clk);
        #1;

        if (regwriteM === 1'b1 &&
            memtoregM === 1'b1 &&
            memwriteM === 1'b0 &&
            aluoutM === 32'h00000020 &&
            writedataM === 32'h12345678 &&
            writeregM === 5'd9 &&
            instrM === 32'h8C090000)
            $display("PASS: Execute-to-Memory transfer");
        else
            $display("FAIL: Execute-to-Memory transfer");

        // Test 2: Store instruction
        @(negedge clk);

        instrE = 32'hAC090000;
        regwriteE = 0;
        memtoregE = 0;
        memwriteE = 1;

        aluout = 32'h00000024;
        writedataE = 32'hDEADBEEF;
        writeregE = 5'd0;

        @(posedge clk);
        #1;

        if (regwriteM === 1'b0 &&
            memtoregM === 1'b0 &&
            memwriteM === 1'b1 &&
            aluoutM === 32'h00000024 &&
            writedataM === 32'hDEADBEEF &&
            instrM === 32'hAC090000)
            $display("PASS: Store instruction transfer");
        else
            $display("FAIL: Store instruction transfer");

        $display("--- EX_MEM TEST COMPLETE ---\n");

        $finish;
    end

endmodule