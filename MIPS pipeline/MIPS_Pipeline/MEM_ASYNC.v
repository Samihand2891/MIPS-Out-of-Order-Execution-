module MEM_ASYNC #(parameter RAM_SIZE = 256)(
    input clk,
    input [$clog2(RAM_SIZE)-1:0] addr,
    output [31:0] instructions
);

    reg [31:0] RAM [RAM_SIZE-1:0];

    initial begin
        $readmemh("meminstr.dat", RAM);
    end

    assign instructions = RAM[addr];

    always @(instructions) begin
        if (instructions !== 32'hxxxxxxxx)
            $display("Fetched instruction %h", instructions);
    end

endmodule