`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.09.2026 00:37:07
// Design Name: 
// Module Name: Main_decoder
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


module Main_decoder(input [5:0] op , 
output memtoreg ,
output memwrite ,
output branch , alusrc ,  
output regdst, regwrite , 
output jump , 
output [1:0] aluop

    );
    reg [8:0] controls;
    assign {regwrite, regdst, alusrc,
branch, memwrite,
memtoreg, jump, aluop} = controls;
    always@(*) 
    case(op) 
    6'b000000 : controls <= 9'b110000010; // R-type
    6'b100011 : controls <= 9'b101001000; //LW
    6'b101011 : controls  <= 9'b001010000; //SW
    6'b000100 : controls <= 9'b000100001; //BEQ
    6'b001000 : controls <= 9'b101000000;
    6'b000010: controls <= 9'b000000100;
    default : controls <= 9'bxxxxxxxxx;
    endcase
endmodule
