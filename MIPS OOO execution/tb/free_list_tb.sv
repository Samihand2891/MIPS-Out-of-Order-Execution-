module free_list_tb;
logic clk =0, rst=1;

logic alloc_valid = 0, free_valid = 0;
logic [5:0] alloc_tag , free_tag;
logic alloc_ready;

free_list dut (.*);

task automatic tick;
clk = 0;
    #5;
    clk = 1;
    #5;
endtask

task automatic expect_offer(input logic [5:0] expected_tag);
        #1;
        if (alloc_ready !== 1'b1 || alloc_tag !== expected_tag)
            $fatal(1, "Expected p%0d, got ready=%b tag=p%0d",
                   expected_tag, alloc_ready, alloc_tag);
    endtask

    task automatic expect_empty;
        #1;
        if (alloc_ready !== 1'b0)
            $fatal(1, "Expected an empty free list, got tag=p%0d",
                   alloc_tag);
    endtask


    initial begin
        $dumpfile("free_list_tb.vcd");
        $dumpvars(0, free_list_tb);

        tick();
        rst = 0;

        // The offer stays at p32 while dispatch is idle.
        expect_offer(6'd32);
        tick();
        expect_offer(6'd32);
        $display("PASS: reset and idle offer");

        // Consume the eight initial tags in order.
        alloc_valid = 1;
        for (int i = 32; i < 40; i++) begin
            expect_offer(i[5:0]);
            tick();
        end
        expect_empty();
        tick(); // An extra request while empty cannot consume a tag.
        expect_empty();
        $display("PASS: p32 through p39 allocated exactly once");

        // Return p5 while empty. It becomes available after the edge.
        free_valid = 1;
        free_tag = 6'd5;
        expect_empty();
        tick();
        expect_offer(6'd5);
        $display("PASS: returned tag becomes available after the edge");

        // Consume p5 and return p6 on the same edge.
        free_tag = 6'd6;
        tick();
        expect_offer(6'd6);
        $display("PASS: simultaneous allocation and return");

        // Consume p6 while attempting to return the reserved tag p0.
        free_tag = 6'd0;
        tick();
        expect_empty();
        $display("PASS: p0 is never offered");

        $finish;
    end














endmodule
