module tb;
    reg clk = 0, en = 0;
    always #5 clk = ~clk;
    wire [13:0] code;
    triangle_wave dut (
        clk,
        en,
        code
    );
    integer i, f;
    initial begin
        f = $fopen("trace.csv", "w");
        @(negedge clk);
        en = 1;
        for (i = 0; i < 2048; i = i + 1) begin
            repeat (16) @(negedge clk);
            if (code !== 6144 + 8 * ((i % 1024 < 512) ? i % 1024 : 1023 - i % 1024)) $fatal;
            $fdisplay(f, "%d,%d,%d,%d", i, code, i % 1024 < 512, en);
        end
        en = 0;
        @(negedge clk);
        if (code !== 8192) $fatal;
        $display("PASS: 2048 DAC codes, midpoint on disable");
        $finish;
    end
    initial #400000 $fatal;
endmodule
