module tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;
    integer f, i;
    initial #200000 $fatal;
    initial f = $fopen("trace.csv", "w");
    reg signed [15:0] sample;
    reg valid;
    wire signed [15:0] mean;
    wire tick;
    boxcar dut (
        clk,
        rst,
        valid,
        sample,
        mean,
        tick
    );
    integer history[0:7];
    integer j, total, count;
    initial begin
        repeat (4) @(negedge clk);
        rst   = 0;
        count = 0;
        for (i = 0; i < 256; i = i + 1) begin
            valid = (i % 11 != 5);
            sample=i<160?((i%64<32?10000:-10000)+(i%2?4000:-4000)):(i<200?32767:-32768);
            if (valid) begin
                history[count%8] = sample;
                count            = count + 1;
            end
            @(negedge clk);
            if (tick !== (valid && count >= 8 && count % 4 == 0)) $fatal;
            if (count >= 8) begin
                total = 0;
                for (j = 0; j < 8; j = j + 1) total = total + history[j];
                if ($signed(mean) !== (total >>> 3)) $fatal;
            end
            if (i < 160) $fdisplay(f, "%d,%d,%d,%d", i, sample + 16384, mean + 16384, tick);
        end
        $display("PASS: signed sliding mean, gaps, extremes and 4:1 decimation");
        $finish;
    end
endmodule
