`timescale 1ns/1ps

module tb_regfile;

    reg clk;
    reg reg_write;

    reg [4:0] read_reg1;
    reg [4:0] read_reg2;
    reg [4:0] write_reg;

    reg [31:0] write_data;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    wire [6:0] segment0, segment1, segment2;
    wire [6:0] segment3, segment4, segment5;

    // DUT
    regfile DUT (
        .clk(clk),
        .reg_write(reg_write),
        .read_reg1(read_reg1),
        .read_reg2(read_reg2),
        .write_reg(write_reg),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .segment0(segment0),
        .segment1(segment1),
        .segment2(segment2),
        .segment3(segment3),
        .segment4(segment4),
        .segment5(segment5)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reg_write = 0;
        read_reg1 = 0;
        read_reg2 = 0;
        write_reg = 0;
        write_data = 0;

        $display("\n--- REGISTER FILE TEST ---");

        // Test 1: Write 0x12345678 into register 1
        @(negedge clk);
        reg_write = 1;
        write_reg = 5'd1;
        write_data = 32'h12345678;

        @(posedge clk);
        #1;

        // Test 2: Read register 1
        reg_write = 0;
        read_reg1 = 5'd1;
        read_reg2 = 5'd0;

        #2;

        if (read_data1 === 32'h12345678)
            $display("PASS: Register 1 read correctly");
        else
            $display("FAIL: Register 1 = %h", read_data1);

        // Test 3: Write register 2
        @(negedge clk);
        reg_write = 1;
        write_reg = 5'd2;
        write_data = 32'hABCDEF12;

        @(posedge clk);
        #1;

        // Test 4: Simultaneous read from registers 1 and 2
        reg_write = 0;
        read_reg1 = 5'd1;
        read_reg2 = 5'd2;

        #2;

        if ((read_data1 === 32'h12345678) &&
            (read_data2 === 32'hABCDEF12))
            $display("PASS: Dual register read");
        else
            $display("FAIL: Dual read: R1=%h R2=%h",
                     read_data1, read_data2);

        // Test 5: Attempt to write to register zero
        @(negedge clk);
        reg_write = 1;
        write_reg = 5'd0;
        write_data = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        reg_write = 0;
        read_reg1 = 5'd0;

        #2;

        if (read_data1 === 32'd0)
            $display("PASS: Register zero always reads zero");
        else
            $display("FAIL: Register zero = %h", read_data1);

        // Test 6: Write disabled
        @(negedge clk);
        reg_write = 0;
        write_reg = 5'd1;
        write_data = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        read_reg1 = 5'd1;
        #2;

        if (read_data1 === 32'h12345678)
            $display("PASS: Write disabled correctly");
        else
            $display("FAIL: Register 1 changed to %h", read_data1);

        $display("--- REGISTER FILE TEST COMPLETE ---\n");
        $finish;
    end

endmodule