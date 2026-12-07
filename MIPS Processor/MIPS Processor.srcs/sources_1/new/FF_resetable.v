`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.09.2026 21:27:46
// Design Name: 
// Module Name: FF_resetable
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


module FF_resetable #(parameter WIDTH = 8) (input  clk , reset , 
input [WIDTH-1 : 0] d , 
output reg [WIDTH-1 : 0] q

    );
    
    always@(posedge clk , posedge reset) begin
    if (reset) 
    q<=0;
    else 
    q<=d;
    end
    
endmodule
