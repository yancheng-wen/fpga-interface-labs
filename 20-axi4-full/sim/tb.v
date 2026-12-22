module tb;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;
    wire av, wv, wl, bready, rv, ready;
    wire [511:0] wd;
    wire [  2:0] state;
    wire [  3:0] beat;
    wire [7:0] passes, len;
    wire [30:0] addr;
    integer n = 0, f, writes = 0, reads = 0, wa = 0, ra = 0;
    reg [511:0] mem[0:15];
    wire ar = n % 4 == 2;
    wire wr = n % 3 != 0;
    wire rr = n % 3 == 1;
    wire dv = ready && n % 5 != 1;
    wire [511:0] rd = mem[reads%16] ^ ((reads == 18) ? 512'd1 : 512'd0);
    axi_test dut (
        clk,
        rst,
        1'b1,
        av,
        wv,
        wd,
        wl,
        ar,
        wr,
        bready,
        2'b0,
        bready,
        rv,
        rr,
        dv,
        rd,
        reads % 16 == 3 || reads % 16 == 15,
        2'b0,
        ready,
        state,
        beat,
        passes,
        addr,
        len
    );
    initial f = $fopen("trace.csv", "w");
    always @(posedge clk) begin
        n <= n + 1;
        if (n > 2) rst <= 0;
        if (n > 300) $fatal;
        if (!rst) begin
            $fdisplay(f, "%d,%d,%d,%d", n, wv && wr, wv && wr && wl, dv);
            if (av && ar || rv && rr) begin
                if (addr[11:0] + 64 * (len + 1) > 4096) $fatal;
                if (addr !== (((av ? wa : ra) % 2) ? 4096 : 3840)) $fatal;
                if (av) wa <= wa + 1;
                else ra <= ra + 1;
            end
            if (wv && wr) begin
                if (wl !== (writes % 16 == 3 || writes % 16 == 15)) $fatal;
                mem[writes%16] <= wd;
                writes         <= writes + 1;
            end
            if (dv) begin
                $display("read %d %b %b %b %b %h", reads, dut.last, wl, rd != wd, dut.resp,
                         rd ^ wd);
                reads <= reads + 1;
            end
            if (state == 6) begin
                $display("fail %d %d %d %d", reads, writes, wa, ra);
                if (passes != 1 || reads != 19 || writes != 32 || wa != 4 || ra != 3) $fatal;
                $display("PASS: split bursts and injected read error");
                $finish;
            end
        end
    end
endmodule
