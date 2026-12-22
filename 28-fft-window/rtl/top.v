module top (
    input sys_100m
);
    reg [7:0] boot = 0;
    always @(posedge sys_100m) boot <= {boot[6:0], 1'b1};
    wire hann, valid, last;
    wire [ 7:0] bin;
    wire [63:0] spectrum;
    pipeline dut (
        sys_100m,
        boot[7],
        hann,
        bin,
        spectrum,
        valid,
        last
    );
    monitor ila (
        .clk   (sys_100m),
        .probe0({hann, valid, last, bin, spectrum})
    );
endmodule
