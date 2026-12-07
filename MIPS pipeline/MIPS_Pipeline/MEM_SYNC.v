module MEM_SYNC #(
    parameter RAM_SIZE = 256
)(
    input clk,
    input mem_write,
    input [31:0] addr,
    input [31:0] writedata,
    output [31:0] readdata
);

    reg [31:0] RAM [RAM_SIZE-1:0];

    // Asynchronous read
    assign readdata = RAM[addr[31:2]];

    // Initialize data memory
    initial begin
        $readmemh("memdata.dat", RAM);
    end

    // Synchronous write
    always @(posedge clk) begin

        if (mem_write && (addr[31:2] < RAM_SIZE)) begin

            RAM[addr[31:2]] <= writedata;

            $display(
                "Address %h now has data %h",
                addr,
                writedata
            );

        end

    end

endmodule