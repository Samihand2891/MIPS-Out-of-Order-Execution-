`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.09.2026 18:18:42
// Design Name: 
// Module Name: dmem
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


module dmem(
input clk , input we , input [31:0] a , input [31:0] wd , output [31:0] rd

    );
    
    reg[31:0] RAM[0:63];
    assign rd = RAM[a[31:2]];
    
    always@(posedge clk) begin
    if(we) 
    RAM[a[31:2]] <=wd;
    end
    
    
endmodule
