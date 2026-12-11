`timescale 1ns/1ps

module alu(input logic [31:0] a , b ,
input logic [2:0] alu_op ,
output logic [31:0] result);


localparam logic [2:0] ALU_AND = 3'b000;
localparam logic [2:0] ALU_OR  = 3'b001;
localparam logic [2:0] ALU_ADD = 3'b010;
localparam logic [2:0] ALU_SUB = 3'b110;
localparam logic [2:0] ALU_SLT  =3'b111;


always @(*) begin

    result =32'd0;
    case (alu_op)
        ALU_AND: result = a & b;
        ALU_OR:  result = a | b;
        ALU_ADD: result = a + b;
        ALU_SUB: result = a - b;
        ALU_SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
        default: begin

        end
    endcase
end






endmodule
