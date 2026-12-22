`timescale 1ns / 1ps
module tb;
    reg clk = 0;
    always #100 clk = ~clk;
    wire [15:0] phase;
    wire signed [15:0] sample;
    wire valid, cfg;
    pipeline dut (
        clk,
        phase,
        sample,
        valid,
        cfg
    );
    integer f, i, target;
    reg [15:0] previous;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (100) @(negedge clk);
        previous = phase;
        for (i = 0; i < 192; i = i + 1) begin
            @(negedge clk);
            if (!valid || phase !== (previous + 16'd1024)) $fatal;
            target = $rtoi(32767.0 * $sin(6.283185307179586 * phase / 65536.0));
            if (^sample === 1'bx || sample - target > 16 || sample - target < -16) $fatal;
            $fdisplay(f, "%d,%d,%d,%d", i, phase, sample + 32768, valid);
            previous = phase;
        end
        $display("PASS: DDS phase and sine samples");
        $finish;
    end
endmodule
