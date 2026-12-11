`timescale 1ns/1ps

module alu_tb();

logic [31:0] a, b;
logic [2:0] alu_op;
logic [31:0] result;


alu dut (
    .a(a),
    .b(b),
    .alu_op(alu_op),
    .result(result)
);
task automatic check (
    input string       name,
    input logic [2:0]  op_exp,
    input logic [31:0] a_in,
    input logic [31:0] b_in,
    input logic [31:0] result_exp
);
a= a_in;
b= b_in;
alu_op= op_exp;
#1;
if(result !== result_exp)
    $fatal(1, "FAIL: ALU operation failed for a=%0d, b=%0d, op=%0b. Expected result=%0d, got result=%0d", a_in, b_in, op_exp, result_exp, result);
$display("PASS: ALU operation passed for a=%0d, b=%0d, op=%0b. Result=%0d", a_in, b_in, op_exp, result);


endtask



initial begin

    $dumpfile("alu_tb.vcd");
    $dumpvars(0, alu_tb);


        check("add", 3'b010,
              32'd7, 32'd3, 32'd10);

        check("sub negative result", 3'b110,
              32'd3, 32'd7, 32'hFFFFFFFC);

        check("and", 3'b000,
              32'hAA, 32'h0F, 32'h0A);

        check("or", 3'b001,
              32'hA0, 32'h0F, 32'hAF);

        check("signed slt: -1 < 1", 3'b111,
              32'hFFFFFFFF, 32'd1, 32'd1);

        check("signed slt: 1 < -1", 3'b111,
              32'd1, 32'hFFFFFFFF, 32'd0);

        check("slt equal operands", 3'b111,
              32'd5, 32'd5, 32'd0);

        check("add wraparound", 3'b010,
              32'hFFFFFFFF, 32'd1, 32'd0);

        check("unsupported operation", 3'b100,
              32'd7, 32'd3, 32'd0);

        $display("All ALU checks completed.");






        $finish;



end


endmodule
