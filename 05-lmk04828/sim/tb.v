`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;
    wire cs, sclk, sdio, complete;
    wire [ 7:0] idx;
    wire [23:0] word;
    profile_writer #(
        .HALF(2),
        .WAIT(4)
    ) dut (
        clk,
        rst,
        cs,
        sclk,
        sdio,
        complete,
        idx,
        word
    );
    integer t = 0, n = 0, bits = 0, f;
    reg [23:0] serial, expected[0:130];

    initial begin
        $readmemh("../sim/profile.hex", expected);
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,cs,sclk,sdio,index,complete");
        #40 rst = 0;
    end

    always @(negedge cs) bits = 0;

    always @(posedge sclk)
        if (!cs) begin
            bits   = bits + 1;
            serial = {serial[22:0], sdio};
        end

    always @(posedge cs)
        if (!rst) begin
            if (bits != 24 || serial !== expected[n] || n >= 131) $fatal;
            n = n + 1;
        end

    always @(posedge clk) begin
        t <= t + 1;
        if (!rst) $fdisplay(f, "%0d,%0d,%0d,%0d,%0d,%0d", t, cs, sclk, sdio, idx, complete);
        if (complete) begin
            if (n != 131) $fatal;
            $display("PASS: 131 SPI writes");
            $fclose(f);
            $finish;
        end
        if (t > 20000) $fatal;
    end
endmodule
