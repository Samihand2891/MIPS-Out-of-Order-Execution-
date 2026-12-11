`timescale 1ns/1ps

module decoder (
    input  logic [31:0] instr,
    output logic supported,
    output logic [2:0] alu_op,
    output logic [4:0] src1_arch,
    output logic [4:0] src2_arch,
    output logic src1_used,
    output logic src2_used,
    output logic [4:0] dst_arch,
    output logic writes_dst,
    output logic use_imm,
    output logic [31:0] imm_ext
);

localparam logic [2:0] ALU_AND = 3'b000 ;
localparam logic [2:0] ALU_OR = 3'b001;
localparam logic [2:0] ALU_ADD = 3'b010 ;

localparam logic [2:0] ALU_SUB = 3'b110 ;
localparam logic [2:0] ALU_SLT = 3'b111 ;


logic [5:0] opcode;
logic [4:0] rs , rt ,rd , shamt;
logic [5:0] funct;
logic [15:0] imm16;

assign opcode = instr[31:26];
assign rs = instr[25:21];
assign rt = instr[20:16];
assign rd = instr[15:11];
assign shamt = instr[10:6];
assign funct = instr[5:0];
assign imm16 = instr[15:0];

always @* begin

     //defaults
    alu_op = ALU_ADD;
    supported = 1'b0;


    src1_arch = rs;
    src2_arch = rt;
    src1_used = 1'b0;
    src2_used = 1'b0;

    dst_arch = 5'd0;
    writes_dst = 1'b0;

    use_imm = 1'b0;
    imm_ext = 32'd0;


    case(opcode)

    6'h00 : begin
        if (shamt == 5'd0) begin
            case (funct)
                6'h20: begin
                    supported = 1'b1;
                    alu_op = ALU_ADD;
                end

                6'h22: begin
                    supported = 1'b1;
                    alu_op = ALU_SUB;
                end

                6'h24: begin
                    supported = 1'b1;
                    alu_op = ALU_AND;
                end

                6'h25: begin
                    supported = 1'b1;
                    alu_op = ALU_OR;
                end

                6'h2A: begin
                    supported = 1'b1;
                    alu_op = ALU_SLT;
                end

                default: begin
                    // Keep unsupported defaults.
                end
            endcase
        end

        if (supported) begin
            src1_used = 1'b1;
            src2_used = 1'b1;
            dst_arch = rd;
        end
    end

    6'h08: begin
        // addi: rt = rs + sign-extended imm
        supported = 1'b1;
        alu_op = ALU_ADD;

        src1_used = 1'b1;
        use_imm = 1'b1;
        dst_arch = rt;

        imm_ext = {{16{imm16[15]}}, imm16};
    end

    default : begin
        // Unsupported instruction: retain defaults.
    end

    endcase

    writes_dst = supported && (dst_arch != 5'd0);

end


endmodule
