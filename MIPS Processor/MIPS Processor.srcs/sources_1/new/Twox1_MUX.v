`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.09.2026 21:32:19
// Design Name: 
// Module Name: Twox1_MUX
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


module Twox1_MUX #(parameter WIDTH = 8)
(input [WIDTH-1: 0] d0 ,d1 , 
input s , 
output [WIDTH-1 : 0]  y

    );
    
    assign y= (s) ? d1 : d0;
    
endmodule
