module top (
    input sys_100m
);
    reg [7:0] startup = 0;
    always @(posedge sys_100m) startup <= {startup[6:0], 1'b1};
    wire [63:0] debug;
    exercise gen (
        sys_100m,
        !startup[7],
        debug
    );
    monitor ila (
        .clk   (sys_100m),
        .probe0(debug)
    );
endmodule
