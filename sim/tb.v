module tb;
    reg clk = 0, rx = 1;
    always #5 clk = ~clk;
    wire tx, de, ok, bad;
    wire [7:0] last;
    serial_echo dut (
        clk,
        rx,
        tx,
        de,
        last,
        ok,
        bad
    );
    integer i, t = 0, f, errors = 0, good = 0;
    reg [9:0] bits;
    always @(posedge clk) begin
        if (t % 20 == 0) $fdisplay(f, "%d,%d,%d,%d", t, rx, de, tx);
        t = t + 1;
        if (bad) errors = errors + 1;
        if (ok) good = good + 1;
    end
    task drive;
        input [9:0] frame;
        begin
            for (i = 0; i < 10; i = i + 1) begin
                rx = frame[i];
                repeat (868) @(negedge clk);
            end
            rx = 1;
        end
    endtask
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (100) @(negedge clk);
        drive({1'b1, 8'h96, 1'b0});
        @(negedge tx);
        repeat (434) @(negedge clk);
        for (i = 0; i < 10; i = i + 1) begin
            if (!de) $fatal;
            bits[i] = tx;
            repeat (868) @(negedge clk);
        end
        if (de || bits !== {1'b1, 8'h96, 1'b0}) $fatal;
        drive({1'b0, 8'h3a, 1'b0});
        repeat (3000) @(negedge clk);
        if (errors != 1 || good != 1 || de) $fatal;
        $display("PASS: 115200 8N1 echo, turnaround and bad stop");
        $finish;
    end
    initial #400000 $fatal;
endmodule
