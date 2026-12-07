
`timescale 1ns/1ps

module TB_ALU;

    reg [31:0] a, b;
    reg [2:0] alucontrol;

    wire [31:0] result;

    ALU DUT (
        .a(a),
        .b(b),
        .alucontrol(alucontrol),
        .result(result)
    );

    initial begin

        $dumpfile("ALU.vcd");
        $dumpvars(0, TB_ALU);

        // AND
        a = 32'hFF00FF00;
        b = 32'h0F0F0F0F;
        alucontrol = 3'b000;
        #10;
        if (result !== 32'h0F000F00)
            $error("AND FAILED");
        else
            $display("AND PASS");

        // OR
        a = 32'hFF00FF00;
        b = 32'h0F0F0F0F;
        alucontrol = 3'b001;
        #10;
        if (result !== 32'hFF0FFF0F)
            $error("OR FAILED");
        else
            $display("OR PASS");

        // ADD
        a = 32'd10;
        b = 32'd20;
        alucontrol = 3'b010;
        #10;
        if (result !== 32'd30)
            $error("ADD FAILED");
        else
            $display("ADD PASS");

        // MUL
        a = 32'd10;
        b = 32'd20;
        alucontrol = 3'b011;
        #10;
        if (result !== 32'd200)
            $error("MUL FAILED");
        else
            $display("MUL PASS");

        // SUB
        a = 32'd30;
        b = 32'd10;
        alucontrol = 3'b110;
        #10;
        if (result !== 32'd20)
            $error("SUB FAILED");
        else
            $display("SUB PASS");

        // SLT: positive < positive
        a = 32'd5;
        b = 32'd10;
        alucontrol = 3'b111;
        #10;
        if (result !== 32'd1)
            $error("SLT FAILED");
        else
            $display("SLT PASS");

        // SLT: negative < positive
        a = -32'sd5;
        b = 32'd10;
        alucontrol = 3'b111;
        #10;
        if (result !== 32'd1)
            $error("SIGNED SLT FAILED");
        else
            $display("SIGNED SLT PASS");

        $display("------------------------------");
        $display("ALU TESTING COMPLETED");
        $display("------------------------------");

        $finish;

    end

endmodule
