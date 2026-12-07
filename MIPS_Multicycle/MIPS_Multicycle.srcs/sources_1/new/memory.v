`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.10.2026 00:28:11
// Design Name: 
// Module Name: memory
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


module memory(input clk , reset , memwrite , 
input [31:0] addr , 
input [31:0] writedata , 
output [31:0] readdata

    );
    
    reg [31:0] RAM [63:0];
    
    initial begin 
    $readmemh();
    end
    
    assign readdata = RAM[addr[31:2]];
    always@(posedge clk) begin
    if(memwrite) begin
    RAM[addr[31:2]] <= writedata;
    end
    end
    
endmodule
