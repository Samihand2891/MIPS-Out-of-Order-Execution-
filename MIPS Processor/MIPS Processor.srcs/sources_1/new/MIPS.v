`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.09.2026 01:12:35
// Design Name: 
// Module Name: MIPS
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


module MIPS(input clk , reset , 
input [31:0] instr , input [31:0] readdata , output [31:0] PC ,output memwrite , output [31:0] aluout , output [31:0] writedata

    );
    
 wire memtoreg , branch , alusrc , regdst , regwrite  ;
 wire jump , pcsrc , zero;
 wire [2:0]alucontrol;
 
 Controller c (instr[31:26] , instr[5:0] , zero,
 memtoreg , memwrite , 
 pcsrc , alusrc, regdst , regwrite ,
 jump , 
  alucontrol );
  Datapath dp ( clk , reset , 
 memtoreg , pcsrc , 
 alusrc , regdst , regwrite , jump , 
 alucontrol , 
 zero, 
 pc, 
 instr , 
 aluout , writedata, 
 readdata);
     
endmodule
