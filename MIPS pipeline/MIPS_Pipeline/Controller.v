module controller (
    input      [5:0] opcode,
    output reg       memtoreg,
    output reg       memwrite,
    output reg       branch,
    output reg       alusrc,
    output reg       regdst,
    output reg       regwrite,
    output reg       jump,
    output reg [1:0] aluop
);

    always @(*) begin
        // Safe defaults make unsupported opcodes inert.
        {regwrite, regdst, alusrc, branch, memwrite,
         memtoreg, jump, aluop} = 9'b0;

        case (opcode)
            6'b000000: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b110000010; // R-type
            6'b100011: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b101001000; // lw
            6'b101011: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b001010000; // sw
            6'b000100: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b000100001; // beq
            6'b001000: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b101000000; // addi
            6'b000010: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b000000100; // j
            6'b011100: {regwrite, regdst, alusrc, branch, memwrite,
                        memtoreg, jump, aluop} = 9'b110000010; // SPECIAL2 mul
            default: ;
        endcase
    end

endmodule
