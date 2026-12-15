module Rs(input logic clk , reset ,
input logic alloc_valid ,
output logic alloc_ready ,
output logic [1:0] alloc_idx,
input logic [2:0] alloc_alu_op,
input logic [2:0] alloc_rob_idx,
input logic alloc_writes_dst,
input logic [5:0] alloc_dst_tag,
input logic alloc_src1_ready ,
input logic [31:0] alloc_src1_value,
input logic [5:0] alloc_src1_tag,
input logic alloc_src2_ready ,
input logic [31:0] alloc_src2_value,
input logic [5:0] alloc_src2_tag
);


logic[3:0] valid;
logic [3:0] writes_dst;
logic [3:0]src1_ready , src2_ready;

logic [2:0] alu_op[0:3];
logic [2:0] rob_idx[0:3];
logic [5:0] dst_tag[0:3];

logic [31:0] src1_value[0:3];
logic [5:0] src1_tag[0:3];
logic [31:0] src2_value[0:3];
logic [5:0] src2_tag[0:3];

logic alloc_fire;

always@(*) begin
    alloc_ready =1'b0;
    alloc_idx=2'd0;

    if(!reset) begin
        for(int i=0; i<4; i++) begin
            if(!alloc_ready && !valid[i]) begin
                alloc_ready=1'b1;
                alloc_idx= i[1:0];
            end
        end
    end
end

assign alloc_fire = alloc_valid && alloc_ready;

always_ff @( posedge clk ) begin

    if(reset) begin
        valid <=4'b0;
    end else begin
        if(alloc_fire) begin
            valid[alloc_idx] <=1'b1;
            alu_op[alloc_idx] <= alloc_alu_op;
            rob_idx[alloc_idx]    <= alloc_rob_idx;
            writes_dst[alloc_idx] <= alloc_writes_dst;
            dst_tag[alloc_idx]    <= alloc_dst_tag;

                src1_ready[alloc_idx] <= alloc_src1_ready;
                src1_value[alloc_idx] <= alloc_src1_value;
                src1_tag[alloc_idx]   <= alloc_src1_tag;

                src2_ready[alloc_idx] <= alloc_src2_ready;
                src2_value[alloc_idx] <= alloc_src2_value;
                src2_tag[alloc_idx]   <= alloc_src2_tag;
        end
    end

end









endmodule
