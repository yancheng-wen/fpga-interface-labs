module tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;
    wire [63:0] debug;
    exercise dut (
        clk,
        rst,
        debug
    );
    integer f, t = 0;
    initial f = $fopen("trace.csv", "w");
    always @(negedge clk) begin
        if ($time > 20) rst <= 0;
        if (!rst) begin
            t <= t + 1;
            if (t < 160)
                $fdisplay(f, "%d,%d,%d,%d", t, dut.valid, dut.accept, dut.valid && dut.last);
            if (t > 1024) begin
                if (dut.error !== 0 || dut.count < 16 || ^dut.count === 1'bx) $fatal;
                $display("PASS: 1024 cycles checked");
                $finish;
            end
        end
    end
    reg stalled = 0;
    reg [32:0] saved;
    always @(posedge clk)
        if (!rst) begin
            if (stalled && (!dut.valid || saved !== {dut.last, dut.data})) $fatal;
            saved   <= {dut.last, dut.data};
            stalled <= dut.valid && !dut.accept;
            if(dut.valid && dut.accept && (dut.data!==dut.count || dut.last!==(&dut.count[3:0])))
                $fatal;
        end
endmodule
