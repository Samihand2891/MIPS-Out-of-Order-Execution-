module arch_regfile (
    input  logic        clk,
    input  logic        rst,

    input  logic        write_enable,
    input  logic [4:0]  write_address,
    input  logic [31:0] write_data,

    input  logic [4:0]  read_address1,
    input  logic [4:0]  read_address2,
    output logic [31:0] read_data1,
    output logic [31:0] read_data2
);

logic [31:0] regfile [1:31];
assign read_data1 = (read_address1 == 5'd0) ? 32'd0 : regfile[read_address1];
assign read_data2 = (read_address2 == 5'd0) ? 32'd0 : regfile[read_address2];

always_ff @(posedge clk) begin
    if(rst) begin
        for (int i=1 ; i<=31;  i++)
        regfile[i] <=32'd0;

    end
    else if (write_enable && write_address != 5'd0) begin
        regfile[write_address] <= write_data;
    end
end


endmodule
