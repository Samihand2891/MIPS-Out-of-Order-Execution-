`timescale 1ns/1ps

module phys_regfile (
    input  logic        clk, rst,

    input  logic        alloc_valid,
    input  logic [5:0]  alloc_tag,

    input  logic        wb_valid,
    input  logic [5:0]  wb_tag,
    input  logic [31:0] wb_data,

    input  logic [5:0]  read_tag1, read_tag2,
    output logic [31:0] read_data1, read_data2,
    output logic        read_ready1, read_ready2
);
    localparam logic [5:0] NUM_PHYS = 6'd40;

    logic [31:0] regs [1:39];
    logic [39:1] ready;
    logic read_stored1, read_stored2;

    assign read_stored1 = (read_tag1 != 6'd0) && (read_tag1 < NUM_PHYS);
    assign read_stored2 = (read_tag2 != 6'd0) && (read_tag2 < NUM_PHYS);

    assign read_data1 = read_stored1 ? regs[read_tag1] : 32'd0;
    assign read_data2 = read_stored2 ? regs[read_tag2] : 32'd0;

    assign read_ready1 = read_stored1 ? ready[read_tag1] : (read_tag1 == 6'd0);
    assign read_ready2 = read_stored2 ? ready[read_tag2] : (read_tag2 == 6'd0);

    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 1; i < 40; i++) begin
                regs[i]  <= 32'd0;
                ready[i] <= (i < 32);
            end
        end else begin
            if (wb_valid && (wb_tag != 6'd0) && (wb_tag < NUM_PHYS)) begin
                regs[wb_tag]  <= wb_data;
                ready[wb_tag] <= 1'b1;
            end

            if (alloc_valid && (alloc_tag != 6'd0) && (alloc_tag < NUM_PHYS))
                ready[alloc_tag] <= 1'b0;
        end
    end
endmodule
