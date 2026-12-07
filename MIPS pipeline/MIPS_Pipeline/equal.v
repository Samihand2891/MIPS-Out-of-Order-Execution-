module equal(input [31:0] srca , writedata , output equalID);

assign equalID = (srca == writedata);

endmodule
