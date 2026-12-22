`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst = 1, ready = 0;
    always #3.2 clk = ~clk;
    wire [63:0] data;
    wire [ 7:0] keep;
    wire valid, last;
    wire [31:0] seq;
    udp_source #(
        .GAP(4)
    ) dut (
        clk,
        rst,
        ready,
        data,
        keep,
        valid,
        last,
        seq
    );

    // Feed a valid reply, a wrong port and a MAC error to the receive monitor.
    reg [63:0] reply;
    reg [3:0] count = 0;
    wire [15:0] reply_count;
    wire [11:0] returned;
    wire accepted;

    always @(posedge clk) if (valid && ready) count <= last ? 0 : count + 1;

    always @* begin
        reply = data;
        case (count)
            0: reply = 64'h0002020000000002;
            1: reply = 64'h0045000801000000;
            3: reply = 64'ha8c0010aa8c05da5;
            4: reply = seq == 1 ? 64'h280089138913020a : 64'h280088138913020a;
            5: reply[47:16] = 32'h34120000;
        endcase
    end
    echo_check rx (
        clk,
        rst,
        reply,
        keep,
        valid && ready,
        last,
        seq == 2 && last,
        reply_count,
        returned,
        accepted
    );
    integer f, t = 0, n = 0;
    reg stall = 0;
    reg [72:0] held;

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,valid,ready,last,seq,data,keep");
        repeat (3) @(negedge clk);
        rst = 0;
    end

    always @(posedge clk) begin
        t     <= t + 1;
        ready <= t % 5 != 2;
        if (t > 150) $fatal;
        if (!rst) begin
            $fdisplay(f, "%0d,%0d,%0d,%0d,%0d,%016h,%02h", t, valid, ready, last, seq, data, keep);
            if (stall && (!valid || held !== {data, keep, last})) $fatal;
            stall <= valid && !ready;
            held  <= {data, keep, last};
            if (valid && ready) begin
                if (last !== (n % 10 == 9) || keep !== (last ? 8'h03 : 8'hff) || seq !== n / 10)
                    $fatal;
                n = n + 1;
                if (n == 30) begin
                    #1;
                    if (reply_count !== 1 || returned !== 12'h234 || accepted) $fatal;
                    $display("PASS: three packets with stalls");
                    $fclose(f);
                    $finish;
                end
            end
        end
    end
endmodule
