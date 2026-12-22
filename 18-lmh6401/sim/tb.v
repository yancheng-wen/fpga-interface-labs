module tb;
    reg clk = 0, enable = 0;
    reg  [5:0] att = 12;
    wire [3:0] cs;
    wire sclk, data, busy;
    wire [15:0] word;
    gain_spi dut (
        clk,
        enable,
        2'd2,
        att,
        cs,
        sclk,
        data,
        busy,
        word
    );
    always #5 clk = ~clk;
    integer i, j, t = 0, f;
    reg [15:0] got, expected;
    always @(posedge clk) begin
        if (t < 1024) $fdisplay(f, "%d,%d,%d,%d", t, cs[0], sclk, data);
        t = t + 1;
    end
    initial begin
        f = $fopen("trace.csv", "w");
        for (i = 0; i < 13; i = i + 1) begin
            if (i == 12) begin
                repeat (30) @(negedge clk);
                enable = 1;
            end
            @(posedge busy);
            for (j = 0; j < 16; j = j + 1) begin
                @(posedge sclk);
                if ((cs ^ 4'hf) !== (1 << (i == 12 ? 2 : i / 3))) $fatal;
                got = {got[14:0], data};
            end
            @(negedge busy);
            expected=(i==12)?16'h020c:(i%3==0?16'h0220:(i%3==1?16'h0427:16'h0545));
            if (got !== expected) $fatal;
        end
        enable = 0;
        repeat (30) @(negedge clk);
        att    = 40;
        enable = 1;
        repeat (40) @(negedge clk);
        if (busy || cs != 15) $fatal;
        $display("PASS: 12 init frames, channel 2 update and range check");
        $finish;
    end
    initial #70000 $fatal;
endmodule
