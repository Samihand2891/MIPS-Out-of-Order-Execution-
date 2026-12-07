module adder#(parameter N =32)(input [N-1:0] a , b , output [N-1:0] sum , output  carry);

wire [N:0] temp;


assign temp = {1'b0 , a} + {1'b0 , b};
assign sum   = temp[N-1:0];
assign carry = temp[N];

endmodule
