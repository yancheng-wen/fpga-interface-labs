`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst_n = 0, dout = 1;
    always #10 clk = ~clk;
    wire cs, sclk, din, valid, error, cfg, id;
    wire [3:0] ch, state;
    wire [23:0] data;
    ad7172_top #(
        .SCLK_FREQ(1000000)
    ) dut (
        clk,
        rst_n,
        cs,
        sclk,
        din,
        dout,
        data,
        ch,
        valid,
        error,
        cfg,
        id,
        state
    );
    integer f, t = 0;
    reg capture = 0;
    always @(posedge clk)
        if (capture) begin
            $fdisplay(f, "%d,%d,%d,%d", t, cs, sclk, dout);
            t = t + 1;
        end
    task check;
        input integer bits;
        input [23:0] expected;
        reg [23:0] word;
        begin
            word = 0;
            repeat (bits) begin
                @(posedge sclk);
                if (cs !== 0) $fatal;
                word = {word[22:0], din};
            end
            if (word !== expected) $fatal(1, "got %h expected %h", word, expected);
        end
    endtask
    task send;
        input integer bits;
        input [31:0] word;
        integer i;
        begin
            for (i = bits - 1; i >= 0; i = i - 1) begin
                @(negedge sclk);
                dout = word[i];
                @(posedge sclk);
            end
            #30 dout = 1;
        end
    endtask
    initial #50000000 $fatal;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (5) @(negedge clk);
        rst_n = 1;
        wait (dut.hw_reset_done);
        check(8, 'h47);
        send(16, 'h00d1);
        check(24, 'h108001);
        check(24, 'h110000);
        check(24, 'h120000);
        check(24, 'h130000);
        check(24, 'h203c10);
        check(24, 'h280014);
        check(24, 'h018000);
        check(24, 'h020040);
        wait (cfg && !cs);
        capture = 1;
        repeat (12) @(negedge clk);
        dout = 0;
        check(8, 'h44);
        send(32, 'h12345600);
        wait (valid);
        if (!id || error || ch !== 0 || data !== 'h123456) $fatal;
        capture = 0;
        repeat (20) @(negedge clk);
        dout = 0;
        check(8, 'h44);
        send(32, 'h65432140);
        wait (valid);
        if (!error || data !== 'h654321) $fatal;
        $display("PASS: ID, eight register writes, sample and status error");
        $finish;
    end
endmodule
