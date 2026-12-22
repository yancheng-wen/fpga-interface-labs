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
    wire signed [15:0] sample = n[0] ? 16'sd420 : 16'sd380;
    wire signed [15:0] baseline, corrected;
    wire busy, tick;
    zero_cal cal (
        clk,
        rst,
        &n,
        1'b1,
        sample,
        baseline,
        corrected,
        busy,
        tick
    );
    wire [63:0] debug = {busy, tick, n[13:0], sample, baseline, corrected};
    monitor ila (
        .clk   (clk),
        .probe0(debug)
    );
endmodule
