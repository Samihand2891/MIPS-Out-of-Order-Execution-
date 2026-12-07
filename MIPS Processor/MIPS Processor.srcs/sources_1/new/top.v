`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 26.09.2026 18:07:50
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
input clk , reset , 
output [31:0] writedata , 
output [31:0] dataaddr , 
output memwrite
    );
    
  wire [31:0] pc;
  wire [31:0] readdata;
  wire [31:0] instr;
 
 MIPS M (.clk(clk) , .reset(reset) , .instr(instr) , .PC(pc) , .readdata(readdata) , .writedata(writedata) , .memwrite(memwrite) , .aluout(dataaddr)  );
 
 imem instruction_memory(.a(pc[7:2]) , .rd(instr));
 
 dmem data_memory (.clk(clk) , .we(memwrite) , .a(dataddr) , .wd(writedata) , .rd(readdata) );
 
 
  
endmodule
