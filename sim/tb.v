`timescale 1ns / 1ps
module tb;
    reg clk = 0;
    always #4 clk = ~clk;
    reg [4:0] a, b;
    wire [4:0] u, v;
    wire [7:0] rx;
    wire dv, err;
    gmii_bridge dut (
        clk,
        a,
        b,
        rx,
        dv,
        err,
        rx,
        dv,
        err,
        u,
        v
    );

    integer f, i, j;
    reg rst = 1, rx_valid = 0;
    reg [7:0] rx_byte = 0;
    wire [7:0] tx;
    wire en;
    wire [31:0] seq, returned;
    wire [15:0] good, bad;
    localparam [687:0] GOLD = {
        128'h55555555555555d50200000000010200,
        128'h0000000208004500003c000040004011,
        128'ha55dc0a80a02c0a80a01138813890028,
        128'h00000000000000010203040506070809,
        128'h0a0b0c0d0e0f10111213141516171819,
        48'h1a1bc48399dc
    };
    localparam [687:0] REPLY = {
        128'h55555555555555d50200000000020200,
        128'h0000000108004500003c123440004011,
        128'h9329c0a80a01c0a80a02138913880028,
        128'h00000000000000010203040506070809,
        128'h0a0b0c0d0e0f10111213141516171819,
        48'h1a1b43d62a0d
    };
    udp_probe #(
        .GAP(16)
    ) test (
        clk,
        rst,
        rx_byte,
        rx_valid,
        1'b0,
        tx,
        en,
        seq,
        good,
        bad,
        returned
    );

    initial begin
        #20000;
        $fatal;
    end

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,ctl_up,ctl_dn,dv,err,rx,tx");
        for (i = 0; i < 1024; i = i + 1) begin
            a = {i[0], i[5:2]};
            b = {i[0] ^ i[1], i[9:6]};
            @(negedge clk);
            if ({rx, dv, err} !== {i[9:2], i[0], i[1]} || u !== a || v !== b) $fatal;
            $fdisplay(f, "%0d,%0d,%0d,%0d,%0d,%02h,%02h", i[9:0], a[4], b[4], dv, err, rx, {
                      v[3:0], u[3:0]});
        end

        rst = 0;
        while (!en) @(negedge clk);
        for (j = 0; j < 86; j = j + 1) begin
            if (!en || tx !== GOLD[687-8*j-:8]) $fatal;
            @(negedge clk);
        end
        if (en || seq !== 1) $fatal;
        for (i = 0; i < 2; i = i + 1) begin
            rx_valid = 1;
            for (j = 0; j < 86; j = j + 1) begin
                rx_byte = REPLY[687-8*j-:8] ^ (i == 1 && j == 85);
                @(negedge clk);
            end
            rx_valid = 0;
            @(negedge clk);
        end
        if (good !== 1 || bad !== 1 || returned !== 0) $fatal;
        $display("PASS: frame, echo, bad FCS and 1024 combinations");
        $fclose(f);
        $finish;
    end
endmodule
