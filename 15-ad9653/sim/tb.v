`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst = 1;
    reg [1:0] fco = 0, hi = 0, lo = 0;
    wire [15:0] data;
    wire valid;
    word_align dut (
        clk,
        rst,
        fco,
        hi,
        lo,
        data,
        valid
    );
    always #2 clk = ~clk;
    integer f, t = 0, i, j;
    reg [15:0] pattern;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (4) @(negedge clk);
        rst = 0;
        @(negedge clk);
        for (i = 0; i < 12; i = i + 1) begin
            pattern = 16'h3cb5 + i;
            for (j = 0; j < 4; j = j + 1) begin
                hi  = pattern >> (14 - 2 * j);
                lo  = pattern >> (6 - 2 * j);
                fco = (i == 4 && j == 1) ? 1 : ((j < 2) ? 3 : 0);
                @(negedge clk);
                if (valid !== (j == 3 && i != 4)) $fatal;
                if (valid && data !== pattern) $fatal;
                $fdisplay(f, "%d,%d,%d,%d", t, fco, hi, valid);
                t = t + 1;
            end
        end
        $display("PASS: byte order, bad FCO rejection and recovery");
        $finish;
    end
endmodule
