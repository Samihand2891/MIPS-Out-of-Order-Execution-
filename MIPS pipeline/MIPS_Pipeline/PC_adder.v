module PC_adder #(parameter WIDTH = 32) (input [WIDTH-1 :0] pc , input [WIDTH-1 :0] offset , output [WIDTH-1 :0] pc_plus );

assign pc_plus = pc + offset;
endmodule   