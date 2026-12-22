module link_status (
    input        clk,
    input  [1:0] async_status,
    output [1:0] stable
);
    (* ASYNC_REG="TRUE" *)reg [1:0] meta = 0;
    (* ASYNC_REG="TRUE" *)reg [1:0] sampled = 0;
    always @(posedge clk) begin
        meta    <= async_status;
        sampled <= meta;
    end
    assign stable = sampled;
endmodule
