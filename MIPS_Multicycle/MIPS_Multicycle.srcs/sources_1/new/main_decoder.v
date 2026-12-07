`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.10.2026 16:42:59
// Design Name: 
// Module Name: main_decoder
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


module main_decoder(
input clk , reset , [5:0] op ,
output memtoreg , memwrite , 
output [1:0] pcrsrc , 
output pcwrite , 
output regdst , regwrite ,
output iord , irwrite ,
output branch , alusrca ,
output [1:0] alusrcb , 
output [1:0] aluop


    );
    
    parameter S0= 4'd0,
    S1 = 4'd1,
    S2 = 4'd2,
    S3=4'd3,
    S4=4'd4,
    S5=4'd5,
    S6=4'd6,
    S7=4'd7,
    S8=4'd8,
    S9 =4'd9,
    S10 = 4'd10,
    S11 = 4'd11;
    
    reg [3:0] currentstate , nextstate;
    reg[14:0] controls;
    
    parameter oplw = 6'b100011;
    parameter opsw = 6'b101011;
    parameter oprtype = 6'b000000;
    parameter opbeq = 6'b000100;
    parameter opaddi = 6'b001000;
    parameter opj = 6'b000010;
    
    assign {pcwrite , memwrite ,irwrite,regwrite,alusrca,branch,iord,memtoreg,regdst,alusrcb,pcsrc,aluop } = controls;
    
    always@(posedge clk or posedge reset) begin
    if (reset) begin
    currentstate <= S0;
    end
    else begin
    currentstate <= nextstate;
    end
    end
    
    always@(*) begin
    nextstate = S0;
    case(currentstate) 
    S0 : begin
    nextstate = S1;
    end
    S1: begin
    if(op == oplw ||op== opsw) begin
    nextstate =S2;
    end 
    else if (op == oprtype) begin
    nextstate = S6;
    end
    else if (op == opbeq)
                    nextstate = S8;
                else if (op == opaddi)
                    nextstate = S9;
                else if (op == opj)
                    nextstate = S11;
                else
                    nextstate = S0;
    
    end
    S2 : begin
    if (op == oplw)
                    nextstate = S3;
                else if (op == opsw)
                    nextstate = S5;
                else
                    nextstate = S0;
            
    
    end
    
    S3 : nextstate = S4;
    S4 : nextstate = S0;
    S5 : nextstate = S0;
    S6 : nextstate = S7;
    S7 : nextstate = S0;
    S8 : nextstate = S0;
    S9 : nextstate = S10;
    S10 : nextstate = S11;
    S11 : nextstate = S0;
    default : nextstate = S0;
    endcase
    end
    
    
    always@(*) begin
    
    case(currentstate) 
    
 S0:  controls = 15'b101_0000_0001_0000;
            S1:  controls = 15'b000_0000_0011_0000;
            S2:  controls = 15'b000_0100_0010_0000;
            S3:  controls = 15'b000_0001_0000_0000;
            S4:  controls = 15'b000_1000_1000_0000;
            S5:  controls = 15'b010_0001_0000_0000;
            S6:  controls = 15'b000_0100_0000_0010;
            S7:  controls = 15'b000_1000_0100_0000;
            S8:  controls = 15'b000_0110_0000_0101;
            S9:  controls = 15'b000_0100_0010_0000;
            S10: controls = 15'b000_1000_0000_0000;
            S11: controls = 15'b100_0000_0000_1000;
    
    default : controls <= 15'b0;
    endcase
    
    
   end
endmodule
