`timescale 1ns/1ps

module phys_regfile_tb;
    logic clk = 0, rst = 1;
    logic alloc_valid = 0, wb_valid = 0;
    logic [5:0] alloc_tag = 0, wb_tag = 0;
    logic [5:0] read_tag1 = 6'd31, read_tag2 = 6'd0;
    logic [31:0] wb_data = 0, read_data1, read_data2;
    logic read_ready1, read_ready2;

    phys_regfile dut (.*);

    task automatic tick;
        #5 clk = 1;
        #5 clk = 0;
    endtask

    initial begin
        $dumpfile("phys_regfile_tb.vcd");
        $dumpvars(0, phys_regfile_tb);

        tick();
        rst = 0;
        if (read_ready1 !== 1'b1 || read_data1 !== 32'd0)
            $fatal(1, "p31 should be ready with value 0 after reset");
        if (read_ready2 !== 1'b1 || read_data2 !== 32'd0)
            $fatal(1, "p0 should be ready with value 0");
        read_tag1 = 6'd32;
        #1;
        if (read_ready1 !== 1'b0)
            $fatal(1, "p32 should start unready");
        $display("PASS: reset readiness");

        wb_valid = 1;
        wb_tag = 6'd32;
        wb_data = 32'd7;
        tick();
        if (read_ready1 !== 1'b1 || read_data1 !== 32'd7)
            $fatal(1, "First writeback to p32 failed");
        $display("PASS: p32 becomes ready with value 7");

        alloc_valid = 1;
        alloc_tag = 6'd32;
        wb_tag = 6'd0;
        wb_data = 32'd88;
        tick();
        alloc_valid = 0;
        if (read_ready1 !== 1'b0)
            $fatal(1, "Reallocation must clear p32 readiness");
        if (read_ready2 !== 1'b1 || read_data2 !== 32'd0)
            $fatal(1, "A writeback to p0 must have no effect");
        $display("PASS: reallocation clears p32 readiness; p0 stays zero");

        wb_tag = 6'd32;
        wb_data = 32'd19;
        tick();
        wb_valid = 0;
        if (read_ready1 !== 1'b1 || read_data1 !== 32'd19)
            $fatal(1, "Second writeback to p32 failed");
        $display("PASS: p32 becomes ready with value 19");
        $finish;
    end
endmodule
