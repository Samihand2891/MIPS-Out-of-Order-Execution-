`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.10.2026 00:22:36
// Design Name: 
// Module Name: controller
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


module controller(input clk , reset ,[5:0] op , input [5:0] funct , zero,
output iord , memwrite , irwrite , regdst,
output memtoreg , regwrite , alusrca , 
output [1:0] alusrcb ,
output [2:0] alucontrol ,
output [1:0] pcsrc , 
output pcen

    );
    
    wire [1:0] aluop;
	wire branch, pcwrite;
	maindec md(clk, reset,op, memtoreg, memwrite, pcsrc, pcwrite, regdst,
				regwrite, iord, irwrite, branch, alusrca, alusrcb, aluop);
	aludecoder ad(funct , aluop , alucontrol);
				assign pcen = (branch & zero) | pcwrite;
endmodule
