module top (
    input       ch_a_a_clk_in_p,
    input       ch_a_a_clk_in_n,
    input [3:0] ch_a_a_data_in_p,
    input [3:0] ch_a_a_data_in_n
);
    wire refclk, fb, fb_g, hi, lo, serial_clk, pclk, lock;
    IBUFDS ib (
        .I (ch_a_a_clk_in_p),
        .IB(ch_a_a_clk_in_n),
        .O (refclk)
    );

    MMCME2_BASE #(
        .CLKIN1_PERIOD(25.0),
        .CLKFBOUT_MULT_F(21.0),
        .CLKOUT0_DIVIDE_F(3.0),
        .CLKOUT1_DIVIDE(21)
    ) mm (
        .CLKIN1  (refclk),
        .CLKFBIN (fb_g),
        .CLKFBOUT(fb),
        .CLKOUT0 (hi),
        .CLKOUT1 (lo),
        .LOCKED  (lock),
        .RST     (1'b0),
        .PWRDWN  (1'b0)
    );
    BUFG gf (
        .I(fb),
        .O(fb_g)
    );
    BUFG gh (
        .I(hi),
        .O(serial_clk)
    );
    BUFG gl (
        .I(lo),
        .O(pclk)
    );
    (* ASYNC_REG="TRUE" *) reg [7:0] boot = 0;

    always @(posedge pclk or negedge lock)
        if (!lock) boot <= 0;
        else boot <= {boot[6:0], 1'b1};
    wire reset = !boot[7];
    wire request;
    control vio (
        .clk       (pclk),
        .probe_out0(request)
    );
    reg prev = 0;

    always @(posedge pclk) prev <= request;
    wire slip = request && !prev;
    wire [27:0] link;
    genvar i;

    generate
        for (i = 0; i < 4; i = i + 1) begin : rx
            wire d;
            IBUFDS inbuf (
                .I (ch_a_a_data_in_p[i]),
                .IB(ch_a_a_data_in_n[i]),
                .O (d)
            );
            ISERDESE2 #(
                .DATA_RATE("SDR"),
                .DATA_WIDTH(7),
                .INTERFACE_TYPE("NETWORKING"),
                .NUM_CE(1),
                .IOBDELAY("NONE")
            ) des (
                .CLK         (serial_clk),
                .CLKB        (~serial_clk),
                .CLKDIV      (pclk),
                .CLKDIVP     (1'b0),
                .D           (d),
                .DDLY        (1'b0),
                .RST         (reset),
                .CE1         (1'b1),
                .CE2         (1'b1),
                .BITSLIP     (slip),
                .DYNCLKDIVSEL(1'b0),
                .DYNCLKSEL   (1'b0),
                .OCLK        (1'b0),
                .OCLKB       (1'b0),
                .OFB         (1'b0),
                .SHIFTIN1    (1'b0),
                .SHIFTIN2    (1'b0),
                .Q1          (link[7*i]),
                .Q2          (link[7*i+1]),
                .Q3          (link[7*i+2]),
                .Q4          (link[7*i+3]),
                .Q5          (link[7*i+4]),
                .Q6          (link[7*i+5]),
                .Q7          (link[7*i+6])
            );
        end
    endgenerate
    wire [23:0] abc;
    wire valid;
    wire [11:0] column, line_no;
    pixels extract (
        pclk,
        reset,
        link,
        abc,
        valid,
        column,
        line_no
    );
    monitor mon (
        .clk   (pclk),
        .probe0({valid, slip, column[9:0], link, abc})
    );
endmodule
