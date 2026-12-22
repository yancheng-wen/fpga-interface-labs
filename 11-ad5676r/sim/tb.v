module tb;
    reg clk = 0, arm = 0;
    wire cs, sck, d;
    wire [23:0] word;
    dac_writer #(
        .PERIOD(20)
    ) dut (
        clk,
        arm,
        cs,
        sck,
        d,
        word
    );
    always #5 clk = ~clk;
    integer n, i, f, t = 0;
    reg [23:0] packet;
    always @(posedge clk)
        if (arm) begin
            $fdisplay(f, "%d,%d,%d,%d", t, cs, sck, d);
            t = t + 1;
        end
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (3) @(negedge clk);
        arm = 1;
        for (n = 0; n < 8; n = n + 1) begin
            @(negedge cs);
            for (i = 0; i < 24; i = i + 1) begin
                @(negedge sck);
                packet = {packet[22:0], d};
            end
            @(posedge cs);
            if (packet !== (24'h300100 + n * 65536 + n * 256)) $fatal;
        end
        arm = 0;
        repeat (50) @(negedge clk);
        if (!cs || !sck) $fatal;
        $display("PASS: 8 decoded DAC writes and disarm");
        $finish;
    end
    initial #80000 $fatal;
endmodule
