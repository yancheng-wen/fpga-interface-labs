module top (
    input sys_100m
);
    reg [3:0] divider = 0;
    reg divclk = 0;
    always @(posedge sys_100m) begin
        if (divider == 9) begin
            divider <= 0;
            divclk  <= !divclk;
        end else divider <= divider + 1;
    end
    wire clk;
    BUFG buf5 (
        .I(divclk),
        .O(clk)
    );
    wire [15:0] phase, sample;
    wire valid, cfg;
    pipeline gen (
        clk,
        phase,
        sample,
        valid,
        cfg
    );
    monitor ila (
        .clk   (clk),
        .probe0({cfg, valid, phase, sample})
    );
endmodule
