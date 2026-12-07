`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.10.2026 18:52:22
// Design Name: 
// Module Name: All_blocks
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


module ff # (parameter WIDTH =8)(input clk , reset , enable ,
 input[WIDTH-1:0] d , output reg [WIDTH-1:0] q

    );
    always@(posedge clk or posedge reset) begin
    if(reset) begin
    q <=8'd0;
    end
    else if (enable)  begin 
    q<=d;
    end
    end
endmodule

module mux2 #(parameter WIDTH =8) (
input [WIDTH-1 :0] a , b , sel , output reg [WIDTH-1 :0]  y);

always@(*) begin
if(sel) begin
y= b;
end
else begin
y = a;
end
end
endmodule

module mux3 #(parameter WIDTH =8) (
input [WIDTH-1 :0] a , b ,c , [1:0] sel , output  [WIDTH-1 :0]  y);

assign result = sel[1] ? c :
                (sel[0] ? b : a);
endmodule




module mux4 #(parameter WIDTH =8) (
input [WIDTH-1 :0] a , b ,c , d, [1:0]sel , output reg [WIDTH-1 :0]  y);

always@(*) begin
case(sel) 
2'b00 : y = a;
2'b01 : y = b;
2'b10: y =c;
2'b11 : y = d;

default : y = 0;

endcase
end
endmodule


module regfile(input clk , input we3 , input [4:0] a1 , a2 , a3 , input[31:0] wd3 , output[31:0] rd1 , rd2);
reg[31:0] rf[31:0];

always@(posedge clk) begin
if(we3 && (a3!=0)) begin
rf[a3] <= wd3;
end
end
assign rd1 = (a1!=0) ? rf[a1] : 32'b0;
assign rd2 = (a2!=0) ? rf[a2] : 32'b0;
endmodule

module sl (input [31:0] a , output [31:0] y);

assign y={a[29:0] , 2'b00};
endmodule

module signext(input [15:0] a , output [31:0] y);
assign y= {{16{a[15]}} , a};
endmodule

module alu (input [31:0] a , b , input [2:0] f , output reg [31:0] y , output zero);
always@(*) begin
case(f) 
3'd0 : y= a&b;
3'd1 : y= a |b;
3'd2 : y= a+b;
3'd6 : y= a-b;

3'd7 :  begin
if (a[31] != b[31])
                y = a[31] ? 32'd1 : 32'd0;
            else
                y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;

end
default y= 32'b0;
endcase
end
assign zero = (y==32'b0);
endmodule

