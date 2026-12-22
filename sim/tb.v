`timescale 1ns / 1ps
module tb;
    reg clk = 0;
    always #4 clk = ~clk;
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
    reg [31:0] before_arp;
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

    integer cycle = 0;
    always @(posedge clk) begin
        cycle <= cycle + 1;
        if (!rst) $fdisplay(f, "%d,%d,%d,%d", cycle, en, rx_valid, good);
    end
    initial begin
        #20000;
        $fatal;
    end

    initial begin
        f = $fopen("trace.csv", "w");
        repeat (4) @(negedge clk);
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
        // Inject a broadcast request and compare every octet including padding and FCS.
        rx_valid = 1;
        for (j = 0; j < 72; j = j + 1) begin
            rx_byte = QUERY[575-8*j-:8];
            @(negedge clk);
        end
        rx_valid = 0;
        @(negedge clk);
        while (en) @(negedge clk);
        before_arp = seq;
        while (!en) @(negedge clk);
        for (j = 0; j < 72; j = j + 1) begin
            if (!en || tx !== ANSWER[575-8*j-:8]) $fatal;
            @(negedge clk);
        end
        if (en || seq !== before_arp || good !== 1 || bad !== 1) $fatal;
        $display("PASS: ARP, frame, echo, bad FCS");
        $fclose(f);
        $finish;
    end
endmodule
