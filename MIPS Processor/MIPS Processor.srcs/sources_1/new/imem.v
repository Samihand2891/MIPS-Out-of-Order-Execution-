`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.09.2026 18:13:57
// Design Name: 
// Module Name: imem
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


module imem(input [5:0] a , output [31:0] rd

    );
    
    reg [31:0]  RAM[0:63];
    
    initial begin
    $readmemh("C:/Users/Sammihan/OneDrive/Desktop/Second brain/projects/MIPS Processor/data_sources/memfile.dat" , RAM);
    end
    
    assign rd = RAM[a];
endmodule
