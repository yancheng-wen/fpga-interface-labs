module tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;
    integer f, i;
    initial #200000 $fatal;
    initial f = $fopen("trace.csv", "w");
    reg signed [15:0] sample;
    reg valid, start;
    wire signed [15:0] baseline, corrected;
    wire busy, tick;
    zero_cal dut (
        clk,
        rst,
        start,
        valid,
        sample,
        baseline,
        corrected,
        busy,
        tick
    );
    integer count, round_id, offset;
    initial begin
        repeat (4) @(negedge clk);
        rst = 0;
        for (round_id = 0; round_id < 2; round_id = round_id + 1) begin
            start = 1;
            valid = 0;
            @(negedge clk);
            start  = 0;
            offset = round_id ? -400 : 400;
            count  = 0;
            for (i = 0; i < 2350; i = i + 1) begin
                valid  = i % 13 != 0;
                sample = offset + (count % 2 ? 20 : -20);
                if (valid) count = count + 1;
                @(negedge clk);
                if (busy !== (count < 2048) || tick !== (count > 2048 && valid)) $fatal;
                if (!busy && $signed(baseline) !== offset) $fatal;
                if (tick && $signed(corrected) !== ($signed(sample) - offset)) $fatal;
                if (round_id == 0 && i >= 2180 && i < 2260)
                    $fdisplay(f, "%d,%d,%d,%d", i, busy, tick, corrected + 20);
            end
            valid  = 1;
            sample = round_id ? 32767 : -32768;
            @(negedge clk);
            if (corrected !== (round_id ? 16'h7fff : 16'h8000)) $fatal;
        end
        $display("PASS: two 2048-sample windows, gaps and saturation");
        $finish;
    end
endmodule
