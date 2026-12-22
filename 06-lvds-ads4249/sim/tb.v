`timescale 1ns / 1ps
module tb;
    reg clk = 0, en = 0;
    always #2 clk = ~clk;
    wire [4:0] tap;
    wire [5:0] width;
    wire finished, good;
    integer t = 0, k = 0, f;
    wire hit = k == 0 ? ((tap >= 3 && tap <= 6) || (tap >= 12 && tap <= 24)) :
               k == 1 ? tap >= 26 : 0;
    wire [11:0] a = t[0] ? 12'haaa : 12'h555;
    wire [11:0] b = hit ? a : 0;
    scan dut (
        clk,
        en,
        a,
        b,
        tap,
        width,
        finished,
        good
    );

    always @(posedge clk) begin
        t <= t + 1;
        if (en) $fdisplay(f, "%0d,%0d,%0d,%0d,%0d,%0d,%0d", t, tap, hit, width, finished, good, k);
        if (t > 3300) $fatal;
    end

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,tap,hit,width,finished,good,case_id");
        for (k = 0; k < 3; k = k + 1) begin
            repeat (3) @(negedge clk);
            en = 1;
            wait (finished);
            @(posedge clk);
            @(negedge clk);
            if (k == 0 && {good, width, tap} !== {1'b1, 6'd13, 5'd18}) $fatal;
            if (k == 1 && {good, width, tap} !== {1'b1, 6'd6, 5'd29}) $fatal;
            if (k == 2 && {good, width} !== 0) $fatal;
            en = 0;
        end
        $display("PASS: two windows, end tap and no valid window");
        $fclose(f);
        $finish;
    end
endmodule
