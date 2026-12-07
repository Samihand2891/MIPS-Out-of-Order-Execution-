`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 00:09:09
// Design Name: 
// Module Name: mips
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


module mips(
input clk , reset ,
input [31:0] readdata , 
output [31:0] addr , writedata , 
output memwrite 
    );
    wire zero ,  pcen , irwrite , regwrite , alusrca , iord , memtoreg , regdst;
    wire [1:0] alusrcb , pcsrc;
    wire [2:0] alucontrol;
    wire [5:0] op,  funct;
    
    controller c( clk , reset , op ,  funct , zero,
 iord , memwrite , irwrite , regdst, memtoreg , regwrite , alusrca , 
 alusrcb ,
 alucontrol ,
 pcsrc , 
pcen);
datapath dp ( clk , reset , pcen,
 iord , irwrite , regdst ,
 memtoreg , memwrite , alusrca,
 alusrcb,
 alucontrol ,
 pcsrc , 
 readdata , 
Op , funct ,
 zero ,
 addr , 
 writedata);
endmodule
