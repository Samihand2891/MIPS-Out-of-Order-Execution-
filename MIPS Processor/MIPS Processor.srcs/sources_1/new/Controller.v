`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.09.2026 18:59:08
// Design Name: 
// Module Name: Controller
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

// Single cycle processor

module Controller(input [5:0] op , funct , 
input zero , 
output memtoreg , memwrite , 
output pcsrc , alusrc,
output regdst , regwrite ,
output jump , 
output [2:0] alucontrol

    );
    wire [1:0] aluop;
    wire branch;
    
    Main_decoder md (op , memtoreg , memwrite , branch , alusrc , regdst , regwrite , jump , aluop );
    ALU_DECODER ad (funct , aluop , alucontrol);
    
    assign pcsrc = zero& branch;
endmodule
