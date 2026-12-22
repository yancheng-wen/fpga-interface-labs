module top (
    input sys_100m
);
    wire clk = sys_100m;
    reg [7:0] boot = 0;
    always @(posedge clk) boot <= {boot[6:0], 1'b1};
    wire rst = !boot[7];
    reg [15:0] n;
    always @(posedge clk)
        if (rst) n <= 0;
        else n <= n + 1;
    wire signed [15:0] sample = (n[5] ? 16'sd10000 : -16'sd10000) + (n[0] ? 16'sd4000 : -16'sd4000);
    wire signed [15:0] mean;
    wire tick;
    boxcar filter (
        clk,
        rst,
        1'b1,
        sample,
        mean,
        tick
    );
    wire [63:0] debug = {15'b0, tick, n, sample, mean};
    monitor ila (
        .clk   (clk),
        .probe0(debug)
    );
endmodule
