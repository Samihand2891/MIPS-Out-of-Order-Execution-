`timescale 1ns/1ps

module Rs_tb;
    logic clk = 0, reset = 1;
    logic alloc_valid = 0, alloc_ready;
    logic [1:0] alloc_idx;
    logic [2:0] alloc_alu_op = 0, alloc_rob_idx = 0;
    logic alloc_writes_dst = 0;
    logic [5:0] alloc_dst_tag = 0;
    logic alloc_src1_ready = 0, alloc_src2_ready = 0;
    logic [31:0] alloc_src1_value = 0, alloc_src2_value = 0;
    logic [5:0] alloc_src1_tag = 0, alloc_src2_tag = 0;

    Rs dut (
        .clk(clk),
        .reset(reset),
        .alloc_valid(alloc_valid),
        .alloc_ready(alloc_ready),
        .alloc_idx(alloc_idx),
        .alloc_alu_op(alloc_alu_op),
        .alloc_rob_idx(alloc_rob_idx),
        .alloc_writes_dst(alloc_writes_dst),
        .alloc_dst_tag(alloc_dst_tag),
        .alloc_src1_ready(alloc_src1_ready),
        .alloc_src1_value(alloc_src1_value),
        .alloc_src1_tag(alloc_src1_tag),
        .alloc_src2_ready(alloc_src2_ready),
        .alloc_src2_value(alloc_src2_value),
        .alloc_src2_tag(alloc_src2_tag)
    );

    // Pack the instruction metadata and both operands for comparison.
    localparam int ENTRY_BITS = 3 + 3 + 1 + 6 + 2 * (1 + 32 + 6);
    logic [ENTRY_BITS-1:0] expected_entry [0:3];

    task automatic tick;
        #5 clk = 1;
        #5 clk = 0;
    endtask

    task automatic expect_offer(input logic [1:0] expected_idx);
        #1;
        if (alloc_ready !== 1'b1 || alloc_idx !== expected_idx)
            $fatal(1, "Expected slot %0d, got ready=%b slot=%0d",
                   expected_idx, alloc_ready, alloc_idx);
    endtask

    task automatic save_expected(input int slot);
        expected_entry[slot] = {
            alloc_alu_op, alloc_rob_idx, alloc_writes_dst, alloc_dst_tag,
            alloc_src1_ready, alloc_src1_value, alloc_src1_tag,
            alloc_src2_ready, alloc_src2_value, alloc_src2_tag
        };
    endtask

    task automatic expect_entry(input int slot);
        logic [ENTRY_BITS-1:0] actual;
        actual = {
            dut.alu_op[slot], dut.rob_idx[slot],
            dut.writes_dst[slot], dut.dst_tag[slot],
            dut.src1_ready[slot], dut.src1_value[slot], dut.src1_tag[slot],
            dut.src2_ready[slot], dut.src2_value[slot], dut.src2_tag[slot]
        };
        if (dut.valid[slot] !== 1'b1 || actual !== expected_entry[slot])
            $fatal(1, "Slot %0d changed: expected=%h actual=%h valid=%b",
                   slot, expected_entry[slot], actual, dut.valid[slot]);
    endtask

    initial begin
        $dumpfile("Rs_tb.vcd");
        $dumpvars(0, Rs_tb);

        tick();
        if (alloc_ready !== 1'b0 || dut.valid !== 4'b0000)
            $fatal(1, "Reset must clear the station and block allocation");
        reset = 0;
        expect_offer(2'd0);
        $display("PASS: reset clears all slots and offers slot 0");

        // An idle clock edge must leave every entry free.
        tick();
        expect_offer(2'd0);
        if (dut.valid !== 4'b0000)
            $fatal(1, "An entry was allocated without alloc_valid");
        $display("PASS: idle does not allocate");

        // Use different payloads, including unready sources and an immediate.
        for (int i = 0; i < 4; i++) begin
            expect_offer(i[1:0]);
            case (i)
                0: alloc_alu_op = 3'b010;
                1: alloc_alu_op = 3'b110;
                2: alloc_alu_op = 3'b000;
                3: alloc_alu_op = 3'b001;
            endcase
            alloc_rob_idx = 3'(i + 4);
            alloc_writes_dst = (i != 3);
            alloc_dst_tag = (i == 3) ? 6'd0 : 6'(i + 32);
            alloc_src1_ready = (i % 2 == 0);
            alloc_src1_value = 32'(100 + i);
            alloc_src1_tag = 6'(i + 1);
            alloc_src2_ready = (i >= 2);
            alloc_src2_value = 32'(200 + i);
            alloc_src2_tag = (i >= 2) ? 6'd0 : 6'(i + 10);
            alloc_valid = 1;
            save_expected(i);
            tick();
            alloc_valid = 0;

            if (dut.valid !== (4'b1111 >> (3 - i)))
                $fatal(1, "Unexpected valid bits after allocation %0d", i);
            for (int j = 0; j <= i; j++)
                expect_entry(j);
            $display("PASS: allocated slot %0d and preserved every payload", i);
        end

        #1;
        if (alloc_ready !== 1'b0)
            $fatal(1, "A full station must block allocation");

        // Try a fifth instruction with a visibly different payload.
        alloc_valid = 1;
        alloc_alu_op = 3'b111;
        alloc_rob_idx = 3'd0;
        alloc_writes_dst = 1;
        alloc_dst_tag = 6'd39;
        alloc_src1_ready = 1;
        alloc_src1_value = 32'hDEADBEEF;
        alloc_src1_tag = 6'd39;
        alloc_src2_ready = 1;
        alloc_src2_value = 32'hCAFEBABE;
        alloc_src2_tag = 6'd38;
        tick();
        if (alloc_ready !== 1'b0 || dut.valid !== 4'b1111)
            $fatal(1, "The fifth instruction changed station occupancy");
        for (int i = 0; i < 4; i++)
            expect_entry(i);
        $display("PASS: fifth instruction rejected without overwriting entries");

        // Reset takes priority even while an allocation is requested.
        reset = 1;
        tick();
        if (dut.valid !== 4'b0000 || alloc_ready !== 1'b0)
            $fatal(1, "Reset did not discard live entries");
        alloc_valid = 0;
        reset = 0;
        expect_offer(2'd0);
        $display("PASS: reset discards occupied entries");

        // A new instruction must replace the old contents of the reused slot.
        save_expected(0);
        alloc_valid = 1;
        tick();
        alloc_valid = 0;
        if (dut.valid !== 4'b0001)
            $fatal(1, "Expected only slot 0 to be occupied after reuse");
        expect_entry(0);
        expect_offer(2'd1);
        $display("PASS: slot 0 reused with fresh metadata after reset");

        $display("All nine RS allocation checks completed.");
        $finish;
    end
endmodule
