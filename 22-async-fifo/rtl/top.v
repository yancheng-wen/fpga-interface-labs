module top (
    input sys_100m
);
    wire wc, rc, locked;
    clocks pll (
        .clk_in1 (sys_100m),
        .reset   (1'b0),
        .locked  (locked),
        .clk_out1(wc),
        .clk_out2(rc)
    );
    (* ASYNC_REG="TRUE" *) reg [3:0] wr = 0, rr = 0;
    always @(posedge wc or negedge locked)
        if (!locked) wr <= 0;
        else wr <= {wr[2:0], 1'b1};
    always @(posedge rc or negedge locked)
        if (!locked) rr <= 0;
        else rr <= {rr[2:0], 1'b1};
    wire full, empty;
    reg [31:0] sent, expected;
    reg [7:0] phase;
    wire push = !phase[7];
    wire [31:0] head;
    reg error;
    always @(posedge wc) begin
        if (!wr[3]) begin
            sent  <= 0;
            phase <= 0;
        end else begin
            phase <= phase + 1;
            if (push && !full) sent <= sent + 1;
        end
    end
    gray_fifo fifo (
        wc,
        !wr[3],
        push,
        sent,
        full,
        rc,
        !rr[3],
        1'b1,
        head,
        empty
    );
    always @(posedge rc) begin
        if (!rr[3]) begin
            expected <= 0;
            error    <= 0;
        end else if (!empty) begin
            expected <= expected + 1;
            if (head != expected) error <= 1;
        end
    end
    monitor ila (
        .clk   (rc),
        .probe0({error, empty, expected[29:0], head})
    );
endmodule
