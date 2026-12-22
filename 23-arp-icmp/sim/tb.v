module tb;
    reg clk = 0, rst = 1, dv = 0;
    always #4 clk = ~clk;
    reg [7:0] rx;
    wire [7:0] tx;
    wire en;
    wire [31:0] arp, done;
    wire [15:0] good, bad;
    echo_peer dut (
        clk,
        rst,
        rx,
        dv,
        1'b0,
        tx,
        en,
        arp,
        good,
        bad,
        done
    );
    integer i, f, t = 0;
    localparam [575:0] QUERY = {
        112'h55555555555555d5ffffffffffff,
        112'h0200000000010806000108000604,
        112'h0001020000000001c0a80a010000,
        112'h00000000c0a80a02000000000000,
        112'h00000000000000000000000082f5,
        16'h2a57
    };
    localparam [575:0] ANSWER = {
        112'h55555555555555d5020000000001,
        112'h0200000000020806000108000604,
        112'h0002020000000002c0a80a020200,
        112'h00000001c0a80a01000000000000,
        112'h0000000000000000000000006b67,
        16'h7e21
    };
    localparam [687:0] PING=688'h55555555555555d502000000000202000000000108004500003c1234400040019339c0a80a01c0a80a020800f4c912340001000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1fe19529a2,PONG=688'h55555555555555d502000000000102000000000208004500003c1234400040019339c0a80a02c0a80a010000fcc912340001000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f1e1a12e6,BAD=688'h55555555555555d502000000000202000000000108004500003c1234400040019339c0a80a01c0a80a020800f4c912340001000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e58d241914a;
    initial #15000 $fatal;
    always @(posedge clk)
        if (!rst) begin
            $fdisplay(f, "%d,%d,%d,%d", t, dv, en, bad);
            t = t + 1;
        end
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (8) @(negedge clk);
        rst = 0;
        dv  = 1;
        for (i = 0; i < 72; i = i + 1) begin
            rx = QUERY[575-i*8-:8];
            @(negedge clk);
        end
        dv = 0;
        while (!en) @(negedge clk);
        for (i = 0; i < 72; i = i + 1) begin
            if (!en || tx !== ANSWER[575-i*8-:8]) $fatal;
            @(negedge clk);
        end
        repeat (16) @(negedge clk);
        dv = 1;
        for (i = 0; i < 86; i = i + 1) begin
            rx = PING[687-i*8-:8];
            @(negedge clk);
        end
        dv = 0;
        while (!en) @(negedge clk);
        for (i = 0; i < 86; i = i + 1) begin
            if (!en || tx !== PONG[687-i*8-:8]) $fatal;
            @(negedge clk);
        end
        repeat (16) @(negedge clk);
        dv = 1;
        for (i = 0; i < 86; i = i + 1) begin
            rx = BAD[687-i*8-:8];
            @(negedge clk);
        end
        dv = 0;
        repeat (100) @(negedge clk);
        if (done !== 2 || arp !== 1 || good !== 1 || bad !== 1) $fatal;
        $display("PASS: ARP, ping and ICMP checksum rejection");
        $finish;
    end
endmodule
