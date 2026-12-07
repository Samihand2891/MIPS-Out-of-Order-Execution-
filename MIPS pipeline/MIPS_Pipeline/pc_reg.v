module pc_reg (
    input            clk,
    input            rst,
    input            stallf,
    input      [7:0] d,
    output reg [7:0] q
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 8'b0;
        else if (!stallf)
            q <= d;
    end

endmodule
