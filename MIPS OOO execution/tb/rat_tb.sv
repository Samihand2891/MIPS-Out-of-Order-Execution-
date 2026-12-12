module rat_tb;
logic clk=0 , rst=1;
always #5 clk = ~clk;

logic [4:0] src1_arch = 0, src2_arch = 0, dst_arch = 0;
logic [5:0] src1_tag, src2_tag, old_dst_tag;
logic [5:0] new_dst_tag = 0;
logic       rename_valid = 0;

logic [5:0] captured_src1_tag, captured_old_dst_tag;




rat dut(.*);

always @(posedge clk) begin
    if(!rst && rename_valid) begin
        captured_src1_tag <= src1_tag;
        captured_old_dst_tag <= old_dst_tag;
    end
end

initial begin
    $dumpfile("rat_tb.vcd");
    $dumpvars(0, rat_tb);

    @(negedge clk);
    rst=0;
    src1_arch=5'd5;
    dst_arch =5'd5;
    new_dst_tag =6'd32;
    rename_valid =1;


    #1;
    if (src1_tag !== 6'd5 || old_dst_tag !== 6'd5)
            $fatal(1, "Before rename: expected both tags to be p5");

        @(posedge clk);
        #1; // Sample after the clocked updates settle.

        if (captured_src1_tag !== 6'd5 || captured_old_dst_tag !== 6'd5)
            $fatal(1, "On rename edge: expected both captures to be p5");

        rename_valid = 0;
        src2_arch = 5'd5; // Model a younger instruction reading r5.
        #1;
        if (src2_tag !== 6'd32)
            $fatal(1, "After rename: expected the younger read to get p32");

        $display("PASS: addi captured p5; younger read sees p32");
        $finish;


end



endmodule
