`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.09.2026 21:54:01
// Design Name: 
// Module Name: alu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module alu(input [31:0] a , input [31:0] b , input[2:0] alucontrol , 
output reg [31:0] result , output reg zero

    );
    
    always@(*) begin
    case(alucontrol) 
    3'b000 : result = a+b;
    3'b001 : result =  a|b;
                             // OR
    3'b010: result = a + b;                         // ADD
    3'b110: result = a - b;   
    3'b111 : result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
    default : result = 32'b0;
    
    
    
    endcase
    assign zero = (result == 32'b0);
    end
endmodule
