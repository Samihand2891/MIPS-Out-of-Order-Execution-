`timescale 1ns/1ps

module tb_IF_ID_reg;

    reg clk, pcsrd, stalld;
    reg [31:0] instr, pcplus4;

    wire [31:0] instrD, pcplus4d;

    IF_ID_reg DUT(
        .pcsrd(pcsrd),
        .clk(clk),
        .stalld(stalld),
        .instr(instr),
        .pcplus4(pcplus4),
        .instrD(instrD),
        .pcplus4d(pcplus4d)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        pcsrd = 0;
        stalld = 0;
        instr = 0;
        pcplus4 = 0;

        $display("\n--- IF_ID REGISTER TEST ---");

        // Normal operation
        @(negedge clk);
        instr = 32'h20080001;
        pcplus4 = 32'h00000004;

        @(posedge clk);
        #1;

        if (instrD === 32'h20080001 &&
            pcplus4d === 32'h00000004)
            $display("PASS: Normal capture");
        else
            $display("FAIL: Normal capture");

        // Stall
        @(negedge clk);
        stalld = 1;
        instr = 32'h20120002;
        pcplus4 = 32'h00000008;

        @(posedge clk);
        #1;

        if (instrD === 32'h20080001 &&
            pcplus4d === 32'h00000004)
            $display("PASS: Stall holds values");
        else
            $display("FAIL: Stall");

        // Flush
        @(negedge clk);
        stalld = 0;
        pcsrd = 1;

        @(posedge clk);
        #1;

        if (instrD === 0 && pcplus4d === 0)
            $display("PASS: Flush");
        else
            $display("FAIL: Flush");

        // Flush priority over stall
        @(negedge clk);
        stalld = 1;
        pcsrd = 1;
        instr = 32'h02484822;

        @(posedge clk);
        #1;

        if (instrD === 0 && pcplus4d === 0)
            $display("PASS: Flush priority");
        else
            $display("FAIL: Flush priority");

        // Resume
        @(negedge clk);
        stalld = 0;
        pcsrd = 0;
        instr = 32'hAC090000;
        pcplus4 = 32'h00000010;

        @(posedge clk);
        #1;

        if (instrD === 32'hAC090000 &&
            pcplus4d === 32'h00000010)
            $display("PASS: Resume operation");
        else
            $display("FAIL: Resume operation");

        $display("--- IF_ID TEST COMPLETE ---\n");
        $finish;
    end

endmodule