module rob (
    input  logic        clk, rst,

    input  logic        alloc_valid,
    input  logic [4:0]  alloc_dst_arch,
    input  logic        alloc_writes_dst,
    input  logic [5:0]  alloc_old_dst_tag,
    input  logic [5:0]  alloc_new_dst_tag,
    output logic        alloc_ready,
    output logic [2:0]  alloc_idx,

    input  logic        complete_valid,
    input  logic [2:0]  complete_idx,
    input  logic [31:0] complete_result,

    output logic        retire_valid,
    output logic [4:0]  retire_dst_arch,
    output logic        retire_writes_dst,
    output logic [31:0] retire_result,
    output logic [5:0]  retire_old_dst_tag,
    output logic [5:0]  retire_new_dst_tag
);

logic [3:0] count ;
logic [2:0] head = 3'd0;
logic [2:0] tail = 3'd0;
logic [31:0] result[0:7];
logic [7:0] valid;
logic [7:0] complete;
logic [4:0] dst_arch[0:7];
logic  writes_dst[0:7];
logic [5:0] old_dst_tag [0:7];
logic [5:0] new_dst_tag [0:7];
logic alloc_fire, complete_fire;


assign alloc_ready  = !rst && (count < 4'd8);
assign alloc_idx    = tail;
assign retire_valid = !rst && (count != 4'd0)
                      && valid[head] && complete[head];
assign alloc_fire = alloc_valid && alloc_ready;
assign complete_fire = complete_valid && valid[complete_idx] && !complete[complete_idx];
assign retire_dst_arch = dst_arch[head];
assign retire_writes_dst = writes_dst[head];
assign retire_result = result[head];
assign retire_old_dst_tag = old_dst_tag[head];
assign retire_new_dst_tag = new_dst_tag[head];




always @(posedge clk ) begin
    if(rst) begin
        head <= 3'd0;
        tail <= 3'd0;
        count <= 4'd0;
        valid <= 8'b0;
        complete <= 8'b0;
    end else begin
        if(alloc_fire) begin
            valid[tail] <=1'b1;
            complete[tail] <=1'b0;
            dst_arch[tail] <= alloc_dst_arch;
            writes_dst[tail] <= alloc_writes_dst;
            old_dst_tag[tail] <= alloc_old_dst_tag;
            new_dst_tag[tail] <= alloc_new_dst_tag;
            tail <= tail + 3'd1;
        end


        if (complete_fire) begin
            complete[complete_idx] <= 1'b1;
            result[complete_idx] <= complete_result;
        end


        if(retire_valid) begin
            valid[head] <=1'b0;
            complete[head] <=1'b0;
            head <= head +3'b1;
        end

        case({alloc_fire, retire_valid})
            2'b10: count <= count + 4'd1;
            2'b01: count <= count - 4'd1;
            default: count <= count;
        endcase
    end


end



endmodule
