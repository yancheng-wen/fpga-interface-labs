module top (
    input        sys_100m,
    output       lmk_reset,
    output       lmk_sync,
    output       lmk_csn,
    output       lmk_sclk,
    inout        lmk_sdio,
    input  [6:0] ads4249_channel_a_data_p_1,
    input  [6:0] ads4249_channel_a_data_n_1,
    input  [6:0] ads4249_channel_b_data_p_1,
    input  [6:0] ads4249_channel_b_data_n_1,
    input        ads4249_data_clk_p_1,
    input        ads4249_data_clk_n_1,
    output       ads4249_sclk_1,
    output       ads4249_sdi_1,
    output       ads4249_cs_n_1,
    output       ads4249_reset_1
);

    reg [19:0] power = 0;

    always @(posedge sys_100m) if (!power[19]) power <= power + 1'b1;
    assign lmk_reset = !power[19];
    reg [17:0] sync_count = 0;

    always @(posedge sys_100m)
        if (!lmk_reset && sync_count < 20480)
            sync_count <= sync_count + 1'b1;
    assign lmk_sync = (sync_count == 20480);
    wire [ 7:0] addr;
    wire [23:0] cmd;
    wire configured, sdo;
    profile_writer writer (
        sys_100m,
        lmk_reset,
        lmk_csn,
        lmk_sclk,
        sdo,
        configured,
        addr,
        cmd
    );
    assign lmk_sdio = lmk_csn ? 1'bz : sdo;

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

    reg [26:0] wait_adc = 0;

    always @(posedge sys_100m)
        if (!configured) wait_adc <= 0;
        else if (!wait_adc[26]) wait_adc <= wait_adc + 1'b1;
    assign ads4249_reset_1 = wait_adc > 500000 && wait_adc < 501000;
    wire test_on, stream, finished, good;
    (* ASYNC_REG="TRUE" *) reg [1:0] aligned = 0;

    always @(posedge sys_100m) aligned <= {aligned[0], good};
    adc_cfg adc (
        sys_100m,
        !wait_adc[26],
        aligned[1],
        ads4249_cs_n_1,
        ads4249_sclk_1,
        ads4249_sdi_1,
        test_on,
        stream
    );
    wire dco, clk;
    IBUFDS ic (
        .I (ads4249_data_clk_p_1),
        .IB(ads4249_data_clk_n_1),
        .O (dco)
    );
    BUFG gc (
        .I(dco),
        .O(clk)
    );
    wire [13:0] p = {ads4249_channel_b_data_p_1, ads4249_channel_a_data_p_1};
    wire [13:0] n = {ads4249_channel_b_data_n_1, ads4249_channel_a_data_n_1};
    wire [13:0] up, dn;
    reg  [13:0] prev;
    wire [ 4:0] tap;
    wire [ 5:0] width;
    wire [27:0] samples;
    localparam [13:0] POL = {7'b0100111, 7'b1111010};
    (* ASYNC_REG="TRUE" *) reg [2:0] trained = 0, normal = 0;
    reg active = 0, stream_q = 0;

    always @(posedge sys_100m) begin
        active   <= test_on || stream || aligned[1];
        stream_q <= stream;
    end
    (* ASYNC_REG="TRUE" *) reg [2:0] cal = 0;

    always @(posedge clk) begin
        cal     <= {cal[1:0], calibrated};
        prev    <= dn;
        trained <= {trained[1:0], active};
        normal  <= {normal[1:0], stream_q};
    end
    genvar j;

    generate
        for (j = 0; j < 14; j = j + 1) begin : lane
            wire d, q;
            IBUFDS ib (
                .I (p[j]),
                .IB(n[j]),
                .O (d)
            );
            IDELAYE2 #(
                .IDELAY_TYPE("VAR_LOAD"),
                .REFCLK_FREQUENCY(200.0)
            ) shift (
                .C         (clk),
                .LD        (1'b1),
                .CNTVALUEIN(tap),
                .IDATAIN   (d),
                .DATAOUT   (q),
                .CE        (1'b0),
                .INC       (1'b0),
                .CINVCTRL  (1'b0),
                .LDPIPEEN  (1'b0),
                .REGRST    (1'b0),
                .DATAIN    (1'b0)
            );
            IDDR #(
                .DDR_CLK_EDGE("SAME_EDGE_PIPELINED")
            ) ddri (
                .C (clk),
                .CE(1'b1),
                .R (1'b0),
                .S (1'b0),
                .D (q),
                .Q1(up[j]),
                .Q2(dn[j])
            );
            assign samples[j*2+:2] = {up[j], prev[j]} ^ {2{POL[j]}};
        end
    endgenerate
    scan aligner (
        clk,
        cal[2] && trained[2],
        samples[13:2],
        samples[27:16],
        tap,
        width,
        finished,
        good
    );
    monitor mon (
        .clk   (clk),
        .probe0({21'd0, normal[2], trained[2], finished, good, tap, width, samples})
    );
endmodule
