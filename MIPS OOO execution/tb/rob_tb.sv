
module rob_tb;
    logic clk = 0, rst = 1;
    logic alloc_valid = 0, alloc_ready;
    logic [4:0] alloc_dst_arch = 0, retire_dst_arch;
    logic alloc_writes_dst = 1, retire_writes_dst;
    logic [2:0] alloc_idx, complete_idx = 0;
    logic complete_valid = 0, retire_valid;
    logic [31:0] complete_result = 0, retire_result;
    logic [5:0] alloc_old_dst_tag = 0, alloc_new_dst_tag = 0;
    logic [5:0] retire_old_dst_tag, retire_new_dst_tag;
    rob dut (.*);
    logic [31:0] r5_value, r6_value;

arch_regfile arf (
    .clk           (clk),
    .rst           (rst),

    .write_enable  (retire_valid && retire_writes_dst),
    .write_address (retire_dst_arch),
    .write_data    (retire_result),

    .read_address1 (5'd5),
    .read_address2 (5'd6),
    .read_data1    (r5_value),
    .read_data2    (r6_value)
);

    task automatic tick;
        #1; clk = 1;
        #1; clk = 0;
        #1;
    endtask

    task automatic allocate(
        input logic [4:0] dst,
        input logic [2:0] slot,
        input logic [5:0] old_tag,
        input logic [5:0] new_tag
    );
        alloc_dst_arch = dst;
        alloc_old_dst_tag = old_tag;
        alloc_new_dst_tag = new_tag;
        alloc_valid = 1;
        #1;
        if (alloc_ready !== 1'b1 || alloc_idx !== slot)
            $fatal(1, "Allocation did not offer slot %0d", slot);
        tick();
        alloc_valid = 0;
    endtask

    task automatic finish_slot(input logic [2:0] slot, input logic [31:0] value);
        complete_valid = 1;
        complete_idx = slot;
        complete_result = value;
        tick();
        complete_valid = 0;
    endtask

    task automatic expect_retire(
        input logic [4:0] dst,
        input logic [31:0] value,
        input logic [5:0] old_tag,
        input logic [5:0] new_tag
    );
        if (retire_valid !== 1'b1 || retire_dst_arch !== dst ||
            retire_result !== value || retire_writes_dst !== 1'b1)
            $fatal(1, "Expected r%0d <- %0d", dst, value);
        if (retire_old_dst_tag !== old_tag || retire_new_dst_tag !== new_tag)
            $fatal(1, "Retiring r%0d: expected old=p%0d new=p%0d, got old=p%0d new=p%0d",
                   dst, old_tag, new_tag, retire_old_dst_tag, retire_new_dst_tag);
    endtask

    always @(posedge clk) begin
        if (retire_valid)
            $display("RETIRE: r%0d, write=%b, value=%0d, old=p%0d, new=p%0d",
                     retire_dst_arch, retire_writes_dst, retire_result,
                     retire_old_dst_tag, retire_new_dst_tag);
    end

    initial begin
        $dumpfile("rob_tb.vcd");
        $dumpvars(0, rob_tb);
        tick();
        rst = 0;
        allocate(5'd5, 3'd0, 6'd5, 6'd32);
        allocate(5'd6, 3'd1, 6'd6, 6'd33);
        finish_slot(3'd1, 32'd22);
        if (retire_valid !== 1'b0) $fatal(1, "Younger slot bypassed head");
        if ({r5_value, r6_value} !== 64'd0)
            $fatal(1, "Architectural state changed before retirement");

        finish_slot(3'd0, 32'd11);
        expect_retire(5'd5, 32'd11, 6'd5, 6'd32);
        allocate(5'd7, 3'd2, 6'd7, 6'd34); // A retires while C allocates.
        if (dut.count !== 4'd2) $fatal(1, "Simultaneous updates changed count");
        if ({r5_value, r6_value} !== {32'd11, 32'd0})
            $fatal(1, "Expected only A's architectural write");

        expect_retire(5'd6, 32'd22, 6'd6, 6'd33);
        tick();
        if (retire_valid !== 1'b0) $fatal(1, "Retired incomplete C");
        if ({r5_value, r6_value} !== {32'd11, 32'd22})
            $fatal(1, "Expected A and B's architectural writes");
        $display("PASS: in-order retirement, tag pairs, architectural writeback, simultaneous allocation");

        rst = 1;
        tick();
        rst = 0;
        for (int i = 0; i < 8; i++)
            allocate(5'(i + 1), i[2:0], 6'(i + 1), 6'(i + 32));
        if (alloc_ready !== 1'b0 || alloc_idx !== 3'd0)
            $fatal(1, "Full detection or tail wrap failed");
        finish_slot(3'd0, 32'd33);
        expect_retire(5'd1, 32'd33, 6'd1, 6'd32);
        if (alloc_ready !== 1'b0) $fatal(1, "Allowed allocation before retirement");
        tick();
        allocate(5'd9, 3'd0, 6'd9, 6'd1);
        if (dut.count !== 4'd8) $fatal(1, "Slot not reused after retirement");

        // Complete the reused slot first, then retire the older seven slots.
        finish_slot(3'd0, 32'd99);
        if (retire_valid !== 1'b0) $fatal(1, "Reused slot bypassed the head");
        for (int i = 1; i < 8; i++) begin
            finish_slot(i[2:0], 32'(i));
            expect_retire(5'(i + 1), 32'(i), 6'(i + 1), 6'(i + 32));
            tick();
        end
        expect_retire(5'd9, 32'd99, 6'd9, 6'd1);
        tick();
        if (dut.count !== 4'd0 || retire_valid !== 1'b0)
            $fatal(1, "ROB not empty after wraparound test");
        $display("PASS: full stall, pointer wrap, and fresh tags after slot reuse");

        // Leave one live entry so the next reset discards pending work.
        allocate(5'd5, 3'd1, 6'd5, 6'd32);
        // Reset with live slots and complete an instruction with no destination.
        rst = 1;
        tick();
        rst = 0;
        alloc_writes_dst = 0;
        allocate(5'd0, 3'd0, 6'd0, 6'd0);
        finish_slot(3'd0, 32'd44);
        if (retire_valid !== 1'b1 || retire_dst_arch !== 5'd0 ||
            retire_writes_dst !== 1'b0 || retire_result !== 32'd44 ||
            retire_old_dst_tag !== 6'd0 || retire_new_dst_tag !== 6'd0)
            $fatal(1, "No-destination instruction did not retire correctly");
        tick();
        if (dut.count !== 4'd0 || retire_valid !== 1'b0)
            $fatal(1, "ROB not empty after retirement");
        $display("PASS: instruction without a register write still retires");
        $finish;
    end
endmodule
