
module ALU (
    input  [31:0] a,
    input  [31:0] b,
    input  [2:0]  alucontrol,
    output reg [31:0] result
);

    wire [31:0] product;

    // 32-bit multiplication
    multiplier #(.N(32)) mul1 (
        .a(a),
        .b(b),
        .product(product)
    );

    always @(*) begin

        case (alucontrol)

            // AND
            3'b000:
                result = a & b;

            // OR
            3'b001:
                result = a | b;

            // ADD
            3'b010:
                result = a + b;

            // MUL (lower 32 bits)
            3'b011:
                result = product;

            // SUB
            3'b110:
                result = a - b;

            // SLT (signed comparison)
            3'b111:
                result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;

            // Safe default
            default:
                result = 32'b0;

        endcase

    end

endmodule

