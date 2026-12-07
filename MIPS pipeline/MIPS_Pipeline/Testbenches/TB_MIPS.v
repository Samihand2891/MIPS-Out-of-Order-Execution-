`timescale 1ns/1ps

module TB_MIPS_CPU;

    reg clk;
    reg res;
    integer i;
    reg failed;

    M_MIPS_CPU MIPS_DUT (
        .clk(clk),
        .res(res)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("MIPS_DUT.vcd");
        $dumpvars(0, MIPS_DUT);

        res = 1'b1;
        failed = 1'b0;

        // Initialize a short program that covers forwarding, a load-use stall,
        // a taken branch, and a jump. Unwritten entries are harmless NOPs.
        #1;
        for (i = 0; i < 256; i = i + 1)
            MIPS_DUT.processor.instruction_memory.RAM[i] = 32'b0;

        MIPS_DUT.processor.instruction_memory.RAM[0]  = 32'h20080005; // addi $t0,$zero,5
        MIPS_DUT.processor.instruction_memory.RAM[1]  = 32'h20090007; // addi $t1,$zero,7
        MIPS_DUT.processor.instruction_memory.RAM[2]  = 32'h01095020; // add   $t2,$t0,$t1
        MIPS_DUT.processor.instruction_memory.RAM[3]  = 32'h01485820; // add   $t3,$t2,$t0
        MIPS_DUT.processor.instruction_memory.RAM[4]  = 32'hAC0B0000; // sw    $t3,0($zero)
        MIPS_DUT.processor.instruction_memory.RAM[5]  = 32'h8C0C0000; // lw    $t4,0($zero)
        MIPS_DUT.processor.instruction_memory.RAM[6]  = 32'h01886820; // add   $t5,$t4,$t0
        MIPS_DUT.processor.instruction_memory.RAM[7]  = 32'h11AD0001; // beq   $t5,$t5,1
        MIPS_DUT.processor.instruction_memory.RAM[8]  = 32'h20100063; // skipped: addi $s0,$zero,99
        MIPS_DUT.processor.instruction_memory.RAM[9]  = 32'h20110001; // addi $s1,$zero,1
        MIPS_DUT.processor.instruction_memory.RAM[10] = 32'h0800000C; // jump to word 12
        MIPS_DUT.processor.instruction_memory.RAM[11] = 32'h20120058; // skipped: addi $s2,$zero,88
        MIPS_DUT.processor.instruction_memory.RAM[12] = 32'h20130003; // addi $s3,$zero,3

        #19;
        res = 1'b0;

        // Allow the program and the final writeback to complete.
        #280;

        if (MIPS_DUT.processor.registers.rf[8] !== 32'd5) begin
            $display("FAIL: $t0 expected 5, got %h", MIPS_DUT.processor.registers.rf[8]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[9] !== 32'd7) begin
            $display("FAIL: $t1 expected 7, got %h", MIPS_DUT.processor.registers.rf[9]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[10] !== 32'd12) begin
            $display("FAIL: $t2 expected 12, got %h", MIPS_DUT.processor.registers.rf[10]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[11] !== 32'd17) begin
            $display("FAIL: $t3 expected 17, got %h", MIPS_DUT.processor.registers.rf[11]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[12] !== 32'd17) begin
            $display("FAIL: $t4 expected 17, got %h", MIPS_DUT.processor.registers.rf[12]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[13] !== 32'd22) begin
            $display("FAIL: $t5 expected 22, got %h", MIPS_DUT.processor.registers.rf[13]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[16] !== 32'd0) begin
            $display("FAIL: taken branch did not skip $s0 update, got %h", MIPS_DUT.processor.registers.rf[16]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[17] !== 32'd1) begin
            $display("FAIL: $s1 expected 1, got %h", MIPS_DUT.processor.registers.rf[17]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[18] !== 32'd0) begin
            $display("FAIL: jump did not skip $s2 update, got %h", MIPS_DUT.processor.registers.rf[18]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[19] !== 32'd3) begin
            $display("FAIL: $s3 expected 3, got %h", MIPS_DUT.processor.registers.rf[19]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.data_memory.RAM[0] !== 32'd17) begin
            $display("FAIL: data memory word 0 expected 17, got %h", MIPS_DUT.processor.data_memory.RAM[0]);
            failed = 1'b1;
        end
        if (MIPS_DUT.processor.registers.rf[0] !== 32'd0) begin
            $display("FAIL: register zero changed, got %h", MIPS_DUT.processor.registers.rf[0]);
            failed = 1'b1;
        end

        if (failed)
            $fatal(1, "Five-stage pipeline integration check failed");

        $display("PASS: forwarding, load-use stall, branch, jump, memory, and register checks passed");
        $finish;
    end

endmodule
