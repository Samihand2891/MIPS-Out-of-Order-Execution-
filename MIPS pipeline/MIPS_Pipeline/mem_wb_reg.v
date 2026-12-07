module mem_wb_reg(
    input clk,

    input [31:0] instrM,

    input regwriteM,
    input memtoregM,

    input [31:0] aluoutM,
    input [31:0] readdata,

    input [4:0] writeregM,

    output reg regwriteW,
    output reg memtoregW,

    output reg [31:0] aluoutW,
    output reg [31:0] readdataW,

    output reg [4:0] writeregW,

    output reg [31:0] instrW
);

    always @(posedge clk) begin

        regwriteW <= regwriteM;
        memtoregW <= memtoregM;

        aluoutW <= aluoutM;
        readdataW <= readdata;

        writeregW <= writeregM;
        instrW <= instrM;

    end

endmodule