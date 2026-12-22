module tb;
    reg wc = 0, rc = 0, rst = 1;
    always #5 wc = ~wc;
    always #7 rc = ~rc;
    wire full, empty;
    wire [31:0] head;
    integer sent = 0, received = 0, t = 0, f, stalls = 0;
    wire push = t < 256 && !t[6];
    gray_fifo dut (
        wc,
        rst,
        push,
        sent,
        full,
        rc,
        rst,
        1'b1,
        head,
        empty
    );
    initial begin
        f = $fopen("trace.csv", "w");
        #40 rst = 0;
    end
    always @(posedge wc)
        if (!rst) begin
            t <= t + 1;
            if (t < 192) $fdisplay(f, "%d,%d,%d,%d", t, push, full, empty);
            if (push && full) stalls <= stalls + 1;
            if (push && !full) sent <= sent + 1;
            if (t == 320) begin
                if (stalls == 0 || sent != received || received < 64 || !empty) $fatal;
                $display("PASS: %d transfers, %d blocked writes", received, stalls);
                $finish;
            end
        end
    always @(posedge rc)
        if (!rst && !empty) begin
            if (head !== received) $fatal;
            received <= received + 1;
        end
endmodule
