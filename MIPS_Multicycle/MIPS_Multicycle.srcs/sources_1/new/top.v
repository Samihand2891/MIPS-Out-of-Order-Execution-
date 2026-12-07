`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.10.2026 00:17:43
// Design Name: 
// Module Name: top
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


module top(
input clk , reset , output [31:0] writedata , addr , 
output memwrite

    );
    
    wire [31:0] readdata;
    
    mips mips(clk , reset , readdata , addr , writedata , memwrite);
    mem mem(clk , reset , memwrite , addr , writedata , readdata);
endmodule
