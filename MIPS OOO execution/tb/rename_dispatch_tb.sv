

module rename_dispatch_tb;
    logic clk = 0, rst = 1;
    logic instr_valid = 0;
    localparam logic [4:0] REG5 = 5'd5;
    localparam logic WRITES_DST = 1'b1;

    logic dispatch_fire, rename_fire, return_fire;
    logic rob_alloc_ready, free_alloc_ready;
    logic [2:0] rob_alloc_idx, saved_rob_idx;
    logic [5:0] free_alloc_tag, src1_tag, rat_old_dst_tag;
    logic [5:0] saved_src1_tag, saved_old_tag, saved_new_tag;
    logic [31:0] operand;
    logic operand_ready;

    logic complete_valid = 0;
    logic retire_valid, retire_writes_dst;
    logic [4:0] retire_dst_arch;
    logic [5:0] retire_old_dst_tag, retire_new_dst_tag;
    logic [31:0] retire_result;

    assign dispatch_fire = instr_valid && rob_alloc_ready &&
                           (!WRITES_DST || free_alloc_ready);
    assign rename_fire = dispatch_fire && WRITES_DST;
    assign return_fire = retire_valid && retire_writes_dst;

    free_list freelist (
        .clk(clk), .rst(rst),
        .alloc_valid(rename_fire), .alloc_ready(free_alloc_ready),
        .alloc_tag(free_alloc_tag),
        .free_valid(return_fire), .free_tag(retire_old_dst_tag)
    );

    rat rat_dut (
        .clk(clk), .rst(rst),
        .src1_arch(REG5), .src1_tag(src1_tag),
        .src2_arch(5'd0), .src2_tag(),
        .dst_arch(REG5), .old_dst_tag(rat_old_dst_tag),
        .rename_valid(rename_fire), .new_dst_tag(free_alloc_tag)
    );

    phys_regfile prf (
        .clk(clk), .rst(rst),
        .alloc_valid(rename_fire), .alloc_tag(free_alloc_tag),
        // The only instruction in this test writes a destination.
        .wb_valid(complete_valid), .wb_tag(saved_new_tag), .wb_data(32'd1),
        .read_tag1(src1_tag), .read_data1(operand), .read_ready1(operand_ready),
        .read_tag2(6'd0), .read_data2(), .read_ready2()
    );

    rob rob_dut (
        .clk(clk), .rst(rst),
        .alloc_valid(dispatch_fire), .alloc_dst_arch(REG5),
        .alloc_writes_dst(WRITES_DST),
        .alloc_old_dst_tag(rat_old_dst_tag),
        .alloc_new_dst_tag(free_alloc_tag),
        .alloc_ready(rob_alloc_ready), .alloc_idx(rob_alloc_idx),
        .complete_valid(complete_valid), .complete_idx(saved_rob_idx),
        .complete_result(32'd1),
        .retire_valid(retire_valid), .retire_writes_dst(retire_writes_dst),
        .retire_dst_arch(retire_dst_arch), .retire_result(retire_result),
        .retire_old_dst_tag(retire_old_dst_tag),
        .retire_new_dst_tag(retire_new_dst_tag)
    );

    // Capture the accepted slot and tags on the dispatch edge.
    always @(posedge clk) begin
        if (rename_fire) begin
            saved_rob_idx  <= rob_alloc_idx;
            saved_src1_tag <= src1_tag;
            saved_old_tag  <= rat_old_dst_tag;
            saved_new_tag  <= free_alloc_tag;
        end
    end

    task automatic tick;
        #5 clk = 1;
        #5 clk = 0;
    endtask

    initial begin
        $dumpfile("rename_dispatch_tb.vcd");
        $dumpvars(0, rename_dispatch_tb);
        tick();
        rst = 0;
        #1;

        if (src1_tag !== 6'd5 || operand_ready !== 1'b1 || operand !== 32'd0 ||
            free_alloc_ready !== 1'b1 || free_alloc_tag !== 6'd32)
            $fatal(1, "Reset: expected r5 to read ready zero from p5 and p32 to be free");

        // Dispatch addi r5, r5, 1.
        instr_valid = 1;
        tick();
        instr_valid = 0;

        if (saved_rob_idx !== 3'd0 || saved_src1_tag !== 6'd5 ||
            saved_old_tag !== 6'd5 || saved_new_tag !== 6'd32)
            $fatal(1, "Dispatch: expected slot 0, source/old p5, and new p32");
        if (src1_tag !== 6'd32 || operand_ready !== 1'b0 ||
            free_alloc_tag !== 6'd33 || retire_valid !== 1'b0)
            $fatal(1, "Dispatch: expected p32 mapped and unready, with p33 free");
        $display("PASS: dispatch captured p5 and allocated unready p32");

        // Complete slot 0 and write value 1 to p32 on the same edge.
        complete_valid = 1;
        tick();
        complete_valid = 0;

        if (operand_ready !== 1'b1 || operand !== 32'd1)
            $fatal(1, "Completion: expected p32 to be ready with value 1");
        if (return_fire !== 1'b1 || retire_dst_arch !== REG5 ||
            retire_old_dst_tag !== 6'd5 || retire_new_dst_tag !== 6'd32 ||
            retire_result !== 32'd1 || free_alloc_tag !== 6'd33)
            $fatal(1, "Completion: expected the retirement payload while p5 is still held");
        $display("PASS: p32 is ready and p5 stays unavailable until retirement");

        // Retirement returns p5 to the free list.
        tick();
        if (free_alloc_ready !== 1'b1 || free_alloc_tag !== 6'd5 ||
            retire_valid !== 1'b0 || src1_tag !== 6'd32 ||
            operand_ready !== 1'b1 || operand !== 32'd1)
            $fatal(1, "Retirement: expected p5 free and r5 still mapped to ready p32");
        $display("PASS: retirement returns p5 and leaves p32 mapped to r5");

        $finish;
    end
endmodule


