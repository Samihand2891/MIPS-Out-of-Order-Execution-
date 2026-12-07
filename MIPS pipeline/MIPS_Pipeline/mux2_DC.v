module mux2_DC #(parameter WIDTH = 32) (input [WIDTH-1 :0] d0 , d1 , input sel , output reg [WIDTH-1 :0] y);

always@(*) begin 
case(sel)
1'b0 : y <= d0;

1'b1 : y<= d1; 

default : y = d0;
endcase
end

endmodule

