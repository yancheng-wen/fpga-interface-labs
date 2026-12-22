`timescale 1ns / 1ps
// Scan the common delay, retain the widest consecutive passing interval.
module scan (
    input             clk,
    input             enable,
    input      [11:0] a,
    input      [11:0] b,
    output reg [ 4:0] tap,
    output reg [ 5:0] width,
    output reg        finished,
    output reg        good
);
    reg [5:0] age, span;
    reg [4:0] best;
    reg [11:0] pa, pb;
    reg mismatch;
    wire ok = ((a == 12'haaa && pa == 12'h555) || (a == 12'h555 && pa == 12'haaa)) &&
              ((b == 12'haaa && pb == 12'h555) || (b == 12'h555 && pb == 12'haaa));
    wire pass = ok && !mismatch;
    wire better = pass && span + 1 > width;
    wire [4:0] center = tap - span[5:1];

    always @(posedge clk) begin
        pa <= a;
        pb <= b;
        if (!enable) begin
            tap      <= 0;
            age      <= 0;
            span     <= 0;
            best     <= 0;
            width    <= 0;
            finished <= 0;
            good     <= 0;
            mismatch <= 0;
        end else if (!finished) begin
            age <= age + 1'b1;
            if (age >= 12 && !ok) mismatch <= 1;
            if (age == 31) begin
                age      <= 0;
                mismatch <= 0;
                span     <= pass ? span + 1'b1 : 0;
                if (better) begin
                    width <= span + 1'b1;
                    best  <= center;
                end
                if (tap == 31) begin
                    finished <= 1;
                    good     <= pass || width != 0;
                    tap      <= better ? center : best;
                end else tap <= tap + 1'b1;
            end
        end
    end
endmodule
