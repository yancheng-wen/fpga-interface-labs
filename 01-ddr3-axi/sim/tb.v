`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst = 1, cal = 0;
    always #5 clk = ~clk;
    integer t = 0, wi = 0, ri = 0;
    reg [511:0] ram[0:15];
    reg started = 0, done = 0, reading = 0, addr = 0;
    wire av, wv, wl, bready, rv, ready;
    wire [511:0] wd;
    wire [2:0] state;
    wire [3:0] beat;
    wire [7:0] passes;
    wire ar = t % 5 == 1, wr = t % 3 != 0, rr = t % 2 == 1, dv = reading && t % 4 != 0;
    wire corrupt = passes == 2 && ri == 5;
    axi_test dut (
        clk,
        rst,
        cal,
        av,
        wv,
        wd,
        wl,
        ar,
        wr,
        done,
        2'b0,
        bready,
        rv,
        rr,
        dv,
        ram[ri] ^ {511'b0, corrupt},
        ri == 15,
        2'b0,
        ready,
        state,
        beat,
        passes
    );
    integer f;

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,cal,state,beat,pass,wvalid,wready,wlast,rvalid,rlast,inject");
        #20 rst = 0;
        #50 cal = 1;
    end

    always @(posedge clk) begin
        t <= t + 1;
        $fdisplay(f, "%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d", t, cal, state, beat, passes,
                  wv, wr, wl, dv, ri == 15, corrupt && dv);
        if (av && ar) addr <= 1;
        if (wv && wr) begin
            if (wl != (wi == 15)) $fatal;
            ram[wi] <= wd;
            wi      <= (wi + 1) % 16;
            if (wl) started <= 1;
        end
        if (addr && started) done <= 1;
        if (done && bready) begin
            addr    <= 0;
            started <= 0;
            done    <= 0;
        end
        if (rv && rr) reading <= 1;
        if (dv && ready) begin
            ri <= (ri + 1) % 16;
            if (ri == 15) reading <= 0;
        end
        if (state == 6) begin
            if (passes !== 2 || beat !== 5) $fatal;
            $display("PASS: two clean bursts and injected error detected at beat 5");
            $fclose(f);
            $finish;
        end
        if (t > 400) $fatal;
    end
endmodule
