`timescale 1ns/1ps

module tb_ID_EX_reg;

    reg clk, flushE;

    reg [4:0] rsD, rtD, rdD;
    reg [31:0] instrD;

    reg regwrite, memtoreg, memwrite;
    reg [2:0] alucontrol;
    reg alusrc, regdst;

    reg [31:0] srca, writedata, signimmD;

    wire regwriteE, memtoregE, memwriteE;
    wire [2:0] alucontrolE;
    wire alusrcE, regdstE;

    wire [31:0] srcaMUX, writedataMUX;
    wire [4:0] rtE, rdE, rsE;
    wire [31:0] signimmE, instrE;

    M_ID_EX_REG DUT(
        .flushE(flushE),
        .clk(clk),
        .rsD(rsD),
        .instrD(instrD),
        .regwrite(regwrite),
        .memtoreg(memtoreg),
        .memwrite(memwrite),
        .alucontrol(alucontrol),
        .alusrc(alusrc),
        .regdst(regdst),
        .srca(srca),
        .writedata(writedata),
        .rtD(rtD),
        .rdD(rdD),
        .signimmD(signimmD),
        .regwriteE(regwriteE),
        .memtoregE(memtoregE),
        .memwriteE(memwriteE),
        .alucontrolE(alucontrolE),
        .alusrcE(alusrcE),
        .regdstE(regdstE),
        .srcaMUX(srcaMUX),
        .writedataMUX(writedataMUX),
        .rtE(rtE),
        .rdE(rdE),
        .signimmE(signimmE),
        .instrE(instrE),
        .rsE(rsE)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        flushE = 0;

        rsD = 5'd8;
        rtD = 5'd9;
        rdD = 5'd10;

        instrD = 32'h01095020;

        regwrite = 1;
        memtoreg = 0;
        memwrite = 0;

        alucontrol = 3'b010;
        alusrc = 0;
        regdst = 1;

        srca = 32'h00000011;
        writedata = 32'h00000022;
        signimmD = 32'h00000044;

        $display("\n--- ID_EX REGISTER TEST ---");

        // Test 1: Normal transfer
        @(posedge clk);
        #1;

        if (regwriteE === 1'b1 &&
            memtoregE === 1'b0 &&
            memwriteE === 1'b0 &&
            alucontrolE === 3'b010 &&
            alusrcE === 1'b0 &&
            regdstE === 1'b1 &&
            srcaMUX === 32'h11 &&
            writedataMUX === 32'h22 &&
            rsE === 5'd8 &&
            rtE === 5'd9 &&
            rdE === 5'd10 &&
            signimmE === 32'h44 &&
            instrE === 32'h01095020)
            $display("PASS: Normal Decode-to-Execute transfer");
        else
            $display("FAIL: Normal transfer");

        // Test 2: Flush
        @(negedge clk);
        flushE = 1;

        @(posedge clk);
        #1;

        if (regwriteE === 0 &&
            memtoregE === 0 &&
            memwriteE === 0 &&
            alucontrolE === 0 &&
            alusrcE === 0 &&
            regdstE === 0 &&
            srcaMUX === 0 &&
            writedataMUX === 0 &&
            rsE === 0 &&
            rtE === 0 &&
            rdE === 0 &&
            signimmE === 0 &&
            instrE === 0)
            $display("PASS: Flush clears controls and data");
        else
            $display("FAIL: Flush");

        // Test 3: Resume normal transfer
        @(negedge clk);
        flushE = 0;
        instrD = 32'h012A4820;

        @(posedge clk);
        #1;

        if (instrE === 32'h012A4820 &&
            regwriteE === 1'b1)
            $display("PASS: Normal operation resumes");
        else
            $display("FAIL: Resume");

        $display("--- ID_EX TEST COMPLETE ---\n");

        $finish;
    end

endmodule