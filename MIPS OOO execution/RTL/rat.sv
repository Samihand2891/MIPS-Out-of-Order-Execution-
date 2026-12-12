`timescale 1ns/1ps
module rat (input logic clk , rst , input logic [4:0] src1_arch , src2_arch , output logic [5:0] src1_tag , src2_tag , input logic [4:0] dst_arch , output logic [5:0] old_dst_tag , input logic rename_valid , input logic [5:0] new_dst_tag);


logic [5:0] mapping [1:31];

assign src1_tag = (src1_arch == 5'd0) ? 6'd0 : mapping[src1_arch];
assign src2_tag = (src2_arch == 5'd0) ? 6'd0 : mapping[src2_arch];
assign old_dst_tag = (dst_arch == 5'd0) ? 6'd0 : mapping[dst_arch];

always_ff @( posedge clk ) begin
    if(rst) begin
        for(int i=1; i<=31; i++) begin
            mapping[i] <= {1'b0 , i[4:0]};
        end
    end

    else if (rename_valid && (dst_arch != 5'd0)) begin
        mapping[dst_arch] <= new_dst_tag;
    end

end

endmodule

