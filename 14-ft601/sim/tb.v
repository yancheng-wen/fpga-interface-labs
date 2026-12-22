module tb;
    reg clk = 0, rst = 1, rxf = 1, txe = 1, empty = 0;
    always #5 clk = ~clk;
    wire oe, rd, wr, drive, pop;
    wire [27:0] left;
    reg  [31:0] cmd = 0;
    fifo245 dut (
        clk,
        rst,
        rxf,
        txe,
        empty,
        cmd,
        oe,
        rd,
        wr,
        drive,
        pop,
        left
    );
    integer f, t = 0, n = 0, reads = 0;
    always @(posedge clk) begin
        $fdisplay(f, "%d,%d,%d,%d", t, txe, empty, wr);
        t = t + 1;
        if (!rd) reads = reads + 1;
        if ((drive && !oe) || (!rd && oe) || (!wr && (txe || empty || !drive))) $fatal;
        if (pop) begin
            if (left !== 32 - n) $fatal;
            n = n + 1;
        end
    end
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (4) @(negedge clk);
        rst = 0;
        rxf = 0;
        cmd = 32;
        @(negedge rd);
        @(posedge clk);
        @(negedge clk);
        rxf = 1;
        repeat (65) begin
            @(negedge clk);
            txe   = t % 5 == 0;
            empty = t % 7 == 0;
        end
        if (n != 32 || reads != 1 || drive || left != 0) $fatal;
        $display("PASS: one read, 32 accepted writes under TXE and empty stalls");
        $finish;
    end
    initial #2000 $fatal;
endmodule
