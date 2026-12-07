module Ex_mem_reg(
    input clk,

    input [31:0] instrE,

    input regwriteE,
    input memtoregE,
    input memwriteE,

    input [31:0] aluout,
    input [31:0] writedataE,

    input [4:0] writeregE,

    output reg regwriteM,
    output reg memtoregM,
    output reg memwriteM,

    output reg [31:0] aluoutM,
    output reg [31:0] writedataM,

    output reg [4:0] writeregM,

    output reg [31:0] instrM
);

    always @(posedge clk) begin

        regwriteM <= regwriteE;
        memtoregM <= memtoregE;
        memwriteM <= memwriteE;

        aluoutM <= aluout;
        writedataM <= writedataE;

        writeregM <= writeregE;
        instrM <= instrE;

        if (instrE !== 32'hxxxxxxxx)
            $display("Instruction in MEM stage = %h", instrE);

    end

endmodule