
module regfile(
    input clk,
    input reg_write,

    input [4:0] read_reg1,
    input [4:0] read_reg2,
    input [4:0] write_reg,

    input [31:0] write_data,

    output [31:0] read_data1,
    output [31:0] read_data2,

    output [6:0] segment0,
    output [6:0] segment1,
    output [6:0] segment2,
    output [6:0] segment3,
    output [6:0] segment4,
    output [6:0] segment5
);

    reg [31:0] rf [31:0];

    reg [3:0] hex_num_0;
    reg [3:0] hex_num_1;
    reg [3:0] hex_num_2;
    reg [3:0] hex_num_3;
    reg [3:0] hex_num_4;
    reg [3:0] hex_num_5;

    integer i;

    // Initialize register file and display registers
    initial begin

        for (i = 0; i < 32; i = i + 1)
            rf[i] = 32'b0;

        hex_num_0 = 4'b0;
        hex_num_1 = 4'b0;
        hex_num_2 = 4'b0;
        hex_num_3 = 4'b0;
        hex_num_4 = 4'b0;
        hex_num_5 = 4'b0;

    end

    // Negative-edge write
    always @(negedge clk) begin

        if (reg_write && (write_reg != 5'd0)) begin

            rf[write_reg] <= write_data;

            // Display $s1 on seven-segment display
            if (write_reg == 5'b10001) begin

                hex_num_0 <= write_data[3:0];
                hex_num_1 <= write_data[7:4];
                hex_num_2 <= write_data[11:8];
                hex_num_3 <= write_data[15:12];
                hex_num_4 <= write_data[19:16];
                hex_num_5 <= write_data[23:20];

                $display("------------------------------------------");
                $display("Data written to $s1 = %h", write_data);
                $display("------------------------------------------");

            end

            case (write_reg)

                5'b10000: $display("content of $s0 = %h", write_data);
                5'b10001: $display("content of $s1 = %h", write_data);
                5'b10010: $display("content of $s2 = %h", write_data);
                5'b10011: $display("content of $s3 = %h", write_data);
                5'b10100: $display("content of $s4 = %h", write_data);

                5'b01000: $display("content of $t0 = %h", write_data);
                5'b01001: $display("content of $t1 = %h", write_data);
                5'b01010: $display("content of $t2 = %h", write_data);

                default: $display("Register %0d written = %h",
                                  write_reg, write_data);

            endcase

        end

    end

    // Asynchronous read ports
    assign read_data1 =
        (read_reg1 == 5'd0) ? 32'b0 : rf[read_reg1];

    assign read_data2 =
        (read_reg2 == 5'd0) ? 32'b0 : rf[read_reg2];

    // Seven-segment decoders
    Seven_Segment_Decoder display_0(hex_num_0, segment0);
    Seven_Segment_Decoder display_1(hex_num_1, segment1);
    Seven_Segment_Decoder display_2(hex_num_2, segment2);
    Seven_Segment_Decoder display_3(hex_num_3, segment3);
    Seven_Segment_Decoder display_4(hex_num_4, segment4);
    Seven_Segment_Decoder display_5(hex_num_5, segment5);

endmodule