`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.09.2026 19:02:32
// Design Name: 
// Module Name: Datapath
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


module Datapath(input clk , reset , 
input memtoreg , pcsrc , 
input alusrc , regdst ,
input regwrite , jump,  
input [2:0] alucontrol , 
output zero, 
output [31:0] pc, 
input [31:0] instr , 
output [31:0] aluout , writedata, 
input [31:0] readdata

    );
    
    wire [4:0] writereg;
    wire [31:0] pcnext , pcnextbr , pcplus4 , pcbranch;
    wire [31:0] signimm , signimmsh;
    wire [31:0] srca  , srcb;
    
    FF_resetable #(32) pcreg (clk , reset , pcnext , pc);
    adder pcadd1 (pc , 32'b100 , pcplus4);
    Left_shift immsh(signimm , signimmsh);
    adder pcadd2 (pcplus4 , signimmsh , pcbranch);
    Twox1_MUX #(32) pcbrmux(pcplus4 ,pcbranch , pcsrc , pcnextbr);
    Twox1_MUX #(32) pcmux (pcnextbr , {pcplus4[31:28] , instr[25:0] , 2'b00} , jump , pcnext);
    
    
    regfile rff(clk , regwrite  , instr[25:21] , instr[20:16] , writereg , result , srca , writedata);
    Twox1_MUX #(5) wrmux (instr[20:16] , instr[15:11] , regdst , writereg);
    Twox1_MUX #(32) resmux (aluout , readdata , memtoreg , result );
    signext sle ( instr[15:0], signimm);
    
    Twox1_MUX #(32) srcbmux (writedata , signimm , alusrc , srcb);
    
    alu alu(srca , srcb , alucontrol , aluout , zero);
    
    
endmodule
