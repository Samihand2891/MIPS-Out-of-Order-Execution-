`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.09.2026 00:16:33
// Design Name: 
// Module Name: ALU_DECODER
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


module ALU_DECODER(input [5:0] funct , input [1:0] aluop ,  output reg [2:0]ALUcontrol   

    );
    
    always@(*) begin
    case (aluop) 
    2'b00 : ALUcontrol <= 3'b010;
    2'b01 : ALUcontrol <= 3'b110;
    default : case(funct) 
    6'b100000 : ALUcontrol <=3'b010;
     6'b100010 : ALUcontrol <=3'b110;
      6'b100100 : ALUcontrol <=3'b000;
       6'b100101 : ALUcontrol <=3'b001;
        6'b101010 : ALUcontrol <=3'b111;
        default :  ALUcontrol <=3'bxxx;
    
    endcase
    
    endcase
    end
    

endmodule
