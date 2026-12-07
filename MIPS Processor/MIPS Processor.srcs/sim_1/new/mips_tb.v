`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.09.2026 17:29:37
// Design Name: 
// Module Name: mips_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module mips_tb(

    );
    
    reg clk; 
    reg reset;
    wire [31:0] writedata;
    wire [31:0] dataaddr;
    wire memwrite;
    integer cycles;
    
    top dut (.clk(clk) , .reset(reset) , .writedata(writedata) , .memwrite(memwrite) , .writedata(writedata));
    
    initial begin 
    reset = 1'b1;
    #22 reset =1'b0;
    
    end
    
    initial begin
    cycles =0;
    forever begin
    @(negedge clk);
    cycles = cycles+1;
    if (cycles >= 200) begin
    $display("simulation timed out for %0d cycles", cycles);
    $finish;

    end
    
    end
    end
    
    always@(negedge clk) begin
    if(memwrite) begin 
    if( (dataaddr == 32'd84) && (writedata == 32'd7) ) begin
 $display("Simulation succeeded at time %0t ns", $time);
                $display("Correct result: memory[84] = 7");
                $finish;    end
    end
    else if (dataaddr != 32'd80) begin
     $display("Simulation failed at time %0t ns", $time);
                $display("Unexpected write: address = %0d, data = %0d", dataaddr, writedata);
                $finish;
    end
    end
    
    
    
    
    
    
    initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
    end 
    
endmodule
