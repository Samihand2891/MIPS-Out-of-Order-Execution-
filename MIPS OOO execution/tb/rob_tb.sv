
module rob_tb;
    logic clk = 0, rst = 1;
    logic alloc_valid = 0, alloc_ready;
    logic [4:0] alloc_dst_arch = 0, retire_dst_arch;
    logic alloc_writes_dst = 1, retire_writes_dst;
    logic [2:0] alloc_idx, complete_idx = 0;
    logic complete_valid = 0, retire_valid;
    logic [31:0] complete_result = 0, retire_result;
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

    task automatic allocate(input logic [4:0] dst, input logic [2:0] slot);
        alloc_dst_arch = dst;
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

    task automatic expect_retire(input logic [4:0] dst, input logic [31:0] value);
        if (retire_valid !== 1'b1 || retire_dst_arch !== dst ||
            retire_result !== value || retire_writes_dst !== 1'b1)
            $fatal(1, "Expected r%0d <- %0d", dst, value);
    endtask

    always @(posedge clk) begin
        if (retire_valid)
            $display("RETIRE: r%0d, write=%b, value=%0d",
                     retire_dst_arch, retire_writes_dst, retire_result);
    end

    initial begin
        $dumpfile("rob_tb.vcd");
        $dumpvars(0, rob_tb);
        tick();
        rst = 0;
        allocate(5'd5, 3'd0);
        allocate(5'd6, 3'd1);
        finish_slot(3'd1, 32'd22);
        if (retire_valid !== 1'b0) $fatal(1, "Younger slot bypassed head");
        finish_slot(3'd0, 32'd11);
        expect_retire(5'd5, 32'd11);
        allocate(5'd7, 3'd2);  // A retires while C allocates.
        if (dut.count !== 4'd2) $fatal(1, "Simultaneous updates changed count");
        expect_retire(5'd6, 32'd22);
        tick();
        if (retire_valid !== 1'b0) $fatal(1, "Retired incomplete C");
        $display("PASS: B completes first; A retires first; simultaneous allocation and retirement");

        rst = 1;
        tick();
        rst = 0;
        for (int i = 0; i < 8; i++) allocate(5'd1, i[2:0]);
        if (alloc_ready !== 1'b0 || alloc_idx !== 3'd0)
            $fatal(1, "Full detection or tail wrap failed");
        finish_slot(3'd0, 32'd33);
        expect_retire(5'd1, 32'd33);
        if (alloc_ready !== 1'b0) $fatal(1, "Allowed allocation before retirement");
        tick();
        allocate(5'd2, 3'd0);
        if (dut.count !== 4'd8) $fatal(1, "Slot not reused after retirement");
        $display("PASS: reset, full stall, wraparound, and reuse after retirement");
        // Reset with live slots and complete an instruction with no destination.
        rst = 1;
        tick();
        rst = 0;
        alloc_writes_dst = 0;
        allocate(5'd0, 3'd0);
        finish_slot(3'd0, 32'd44);
        if (retire_valid !== 1'b1 || retire_dst_arch !== 5'd0 ||
            retire_writes_dst !== 1'b0 || retire_result !== 32'd44)
            $fatal(1, "No-destination instruction did not retire correctly");
        tick();
        if (dut.count !== 4'd0 || retire_valid !== 1'b0)
            $fatal(1, "ROB not empty after retirement");
        $display("PASS: instruction without a register write still retires");
        $finish;
    end
endmodule
