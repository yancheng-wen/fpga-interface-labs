module top (
    input        sys_100m,
    input        rgmii_rxc,
    input        rgmii_rxctl,
    input  [3:0] rgmii_rxd,
    output       rgmii_txc,
    output       rgmii_txctl,
    output [3:0] rgmii_txd,
    output       e_reset
);

    wire raw, fb, clk200, lock;
    PLLE2_BASE #(
        .CLKIN1_PERIOD (10.0),
        .CLKFBOUT_MULT (10),
        .CLKOUT0_DIVIDE(5)
    ) pll (
        .CLKIN1  (sys_100m),
        .CLKFBIN (fb),
        .CLKFBOUT(fb),
        .CLKOUT0 (raw),
        .LOCKED  (lock),
        .RST     (1'b0),
        .PWRDWN  (1'b0)
    );
    BUFG g (
        .I(raw),
        .O(clk200)
    );
    reg [5:0] warm = 0;

    always @(posedge clk200)
        if (!lock) warm <= 0;
        else if (!warm[5]) warm <= warm + 1'b1;
    wire calibrated;
    IDELAYCTRL ctl (
        .REFCLK(clk200),
        .RST   (!warm[5]),
        .RDY   (calibrated)
    );

    reg [22:0] countdown = 0;

    always @(posedge clk200)
        if (!calibrated) countdown <= 0;
        else if (!countdown[22]) countdown <= countdown + 1'b1;
    assign e_reset = countdown[22];
    wire clk = rgmii_rxc;
    wire [4:0] d = {rgmii_rxctl, rgmii_rxd};
    wire [4:0] rise, fall, first, second, q;
    wire [7:0] rx;
    wire dv, err;

    // Use RXC for both directions, matching the full-duplex carrier design.
    (* ASYNC_REG="TRUE" *) reg [3:0] boot = 0;
    // Synchronize the stable PHY reset level into the unrelated RXC domain.

    always @(posedge clk) boot <= {boot[2:0], e_reset};
    wire [7:0] tx;
    wire en;
    wire [31:0] seq, returned;
    wire [15:0] good_count, bad_count;
    gmii_bridge bridge (
        clk,
        rise,
        fall,
        rx,
        dv,
        err,
        tx,
        en,
        1'b0,
        first,
        second
    );
    echo_peer probe (
        clk,
        !boot[3],
        rx,
        dv,
        err,
        tx,
        en,
        seq,
        good_count,
        bad_count,
        returned
    );

    assign {rgmii_txctl, rgmii_txd} = q;
    genvar j;

    generate
        for (j = 0; j < 5; j = j + 1) begin : lanes
            wire delayed;
            IDELAYE2 #(
                .IDELAY_TYPE("FIXED"),
                .IDELAY_VALUE(30),
                .REFCLK_FREQUENCY(200.0)
            ) delay_cell (
                .IDATAIN   (d[j]),
                .DATAOUT   (delayed),
                .DATAIN    (1'b0),
                .C         (1'b0),
                .CE        (1'b0),
                .INC       (1'b0),
                .LD        (1'b0),
                .LDPIPEEN  (1'b0),
                .CNTVALUEIN(5'b0),
                .CINVCTRL  (1'b0),
                .REGRST    (1'b0)
            );
            IDDR #(
                .DDR_CLK_EDGE("SAME_EDGE_PIPELINED")
            ) ddri (
                .C (clk),
                .D (delayed),
                .CE(1'b1),
                .S (1'b0),
                .R (1'b0),
                .Q1(rise[j]),
                .Q2(fall[j])
            );
            ODDR #(
                .DDR_CLK_EDGE("SAME_EDGE")
            ) ddro (
                .C (clk),
                .D1(first[j]),
                .D2(second[j]),
                .Q (q[j]),
                .CE(1'b1),
                .R (1'b0),
                .S (1'b0)
            );
        end
    endgenerate
    ODDR #(
        .DDR_CLK_EDGE("SAME_EDGE")
    ) txc (
        .C (clk),
        .D1(1'b1),
        .D2(1'b0),
        .Q (rgmii_txc),
        .CE(1'b1),
        .R (1'b0),
        .S (1'b0)
    );
    monitor mon (
        .clk(clk),
        .probe0({
            good_count[7:0],
            bad_count[7:0],
            seq[7:0],
            returned[7:0],
            boot[3],
            en,
            dv,
            err,
            rx,
            first,
            second,
            rise,
            fall
        })
    );
endmodule
