module IF_ID_reg (
    input            pcsrd,
    input            clk,
    input            stalld,
    input      [31:0] instr,
    input      [31:0] pcplus4,
    output reg [31:0] instrD,
    output reg [31:0] pcplus4d
);

    // Flush has priority over a stall so a redirect can discard stale fetch data.
    always @(posedge clk) begin
        if (pcsrd) begin
            instrD   <= 32'b0;
            pcplus4d <= 32'b0;
        end else if (!stalld) begin
            instrD   <= instr;
            pcplus4d <= pcplus4;
        end
    end

endmodule
