`timescale 1ns/1ps
module decoder_tb;

    logic [31:0] instr;
    logic supported;
    logic [2:0] alu_op;
    logic [4:0] src1_arch;
    logic [4:0] src2_arch;
    logic src1_used;
    logic src2_used;
    logic [4:0] dst_arch;
    logic writes_dst;
    logic use_imm;
    logic [31:0] imm_ext;

    decoder dut (
        .instr(instr),
        .supported(supported),
        .alu_op(alu_op),
        .src1_arch(src1_arch),
        .src2_arch(src2_arch),
        .src1_used(src1_used),
        .src2_used(src2_used),
        .dst_arch(dst_arch),
        .writes_dst(writes_dst),
        .use_imm(use_imm),
        .imm_ext(imm_ext)
    );

    task automatic check_rtype (input string name , input logic [5:0] function_code , input logic [2:0] expected_op , input logic [4:0] destination);
        instr = {6'h00 , 5'd5 , 5'd2 , destination , 5'd0 , function_code};
        #1; // Allow the combinational decoder to settle.

        if (supported !== 1'b1 ||
            alu_op !== expected_op ||
            src1_arch !== 5'd5 || src1_used !== 1'b1 ||
            src2_arch !== 5'd2 || src2_used !== 1'b1 ||
            dst_arch !== destination ||
            writes_dst !== (destination != 5'd0) ||
            use_imm !== 1'b0 ||
            imm_ext !== 32'd0)
            $fatal(1, "FAIL: %s", name);

        $display("PASS: %s decode", name);
    endtask

    task automatic check_unsupported (
        input string       name,
        input logic [31:0] instruction
    );
        instr = instruction;
        #1;

        if (supported !== 1'b0 ||
            src1_used !== 1'b0 || src2_used !== 1'b0 ||
            dst_arch !== 5'd0 || writes_dst !== 1'b0 ||
            use_imm !== 1'b0 || imm_ext !== 32'd0)
            $fatal(1, "FAIL: %s", name);

        $display("PASS: %s", name);
    endtask








    initial begin
        $dumpfile("decoder_tb.vcd");
        $dumpvars(0, decoder_tb);

        instr = {6'h00 , 5'd5 , 5'd2 , 5'd6 , 5'd0 , 6'h20}; // add $6, $5, $2
        #1; // Allow the combinational decoder to settle.

        if (supported !== 1'b1 ||
            alu_op !== 3'b010 ||
            src1_arch !== 5'd5 || src1_used !== 1'b1 ||
            src2_arch !== 5'd2 || src2_used !== 1'b1 ||
            dst_arch !== 5'd6 || writes_dst !== 1'b1 ||
            use_imm !== 1'b0)
            $fatal(1, "FAIL: add decode");

        $display("PASS: add decode");

        instr = {6'h08 , 5'd5 , 5'd5 , 16'hFFFD}; // addi $5, $5, -3
        #1;

        if (supported !== 1'b1 ||
            alu_op !== 3'b010 ||
            src1_arch !== 5'd5 || src1_used !== 1'b1 ||
            src2_used !== 1'b0 ||
            dst_arch !== 5'd5 || writes_dst !== 1'b1 ||
            use_imm !== 1'b1 ||
            imm_ext !== 32'hFFFFFFFD)
            $fatal(1, "FAIL: addi decode");


        $display("PASS : addi decode and sign extension");


        instr = {6'h3F , 26'hd0};
        #1;

        if(supported !== 1'b0)
            $fatal(1, "FAIL: unsupported instruction decode");

        $display("PASS: unsupported instruction decode");






        check_rtype("add", 6'h20, 3'b010, 5'd6);
        check_rtype("sub", 6'h22, 3'b110, 5'd7);
        check_rtype("and", 6'h24, 3'b000, 5'd8);
        check_rtype("or", 6'h25, 3'b001, 5'd9);
        check_rtype("slt", 6'h2A, 3'b111, 5'd10);

        check_unsupported("unsupported instruction", {6'h3F , 26'hd0});

        check_unsupported("unsupported instruction", {6'h00 , 5'd5 , 5'd2 , 5'd6 , 5'd0 , 6'h3F});
        $display("All decoder checks completed.");
        $finish;


    end










endmodule
