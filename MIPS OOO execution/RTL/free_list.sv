module free_list(input logic clk , rst , input logic alloc_valid , output logic alloc_ready , output logic [5:0] alloc_tag , input logic [5:0] free_tag , input logic free_valid  );

logic [39:0] freebitmap; // 40 bits for 40 physical registers

always @* begin
    alloc_ready =1'b0;
    alloc_tag =6'b0;


    if(!rst) begin
        for(int i=1; i<40; i++) begin
            if(!alloc_ready && freebitmap[i]) begin
                alloc_ready =1'b1;
                alloc_tag = i[5:0];
            end
        end
    end
end

always_ff @( posedge clk ) begin
    if(rst) begin
        freebitmap <={8'hFF , 32'd0};
    end else begin
        if (free_valid && (free_tag != 6'd0) && (free_tag < 6'd40))
                freebitmap[free_tag] <= 1'b1;

            if (alloc_valid && alloc_ready)
                freebitmap[alloc_tag] <= 1'b0;
    end

end

endmodule

