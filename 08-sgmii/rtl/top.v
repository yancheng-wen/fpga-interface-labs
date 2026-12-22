module top (
    input  sys_clk_p,
    input  sys_clk_n,
    input  gtrefclk_p,
    input  gtrefclk_n,
    input  rxp,
    input  rxn,
    output txp,
    output txn,
    output S_PHY_REST
);
    wire raw, ind, clk, done, iso, dv, err, en;
    wire [7:0] tx, rx;
    wire [15:0] status, good, bad;
    wire [31:0] seq, returned;
    IBUFDS ib (
        .I (sys_clk_p),
        .IB(sys_clk_n),
        .O (raw)
    );
    BUFG gb (
        .I(raw),
        .O(ind)
    );
    // Release the external PHY first, then the PCS after a second guard interval.
    reg [22:0] power = 0;
    always @(posedge ind) if (!power[22]) power <= power + 1;
    assign S_PHY_REST = power[21] || power[22];
    sgmii_pcs pcs (
        .gtrefclk_p            (gtrefclk_p),
        .gtrefclk_n            (gtrefclk_n),
        .txp                   (txp),
        .txn                   (txn),
        .rxp                   (rxp),
        .rxn                   (rxn),
        .userclk2_out          (clk),
        .independent_clock_bufg(ind),
        .resetdone             (done),
        .gmii_txd              (tx),
        .gmii_tx_en            (en),
        .gmii_tx_er            (1'b0),
        .gmii_rxd              (rx),
        .gmii_rx_dv            (dv),
        .gmii_rx_er            (err),
        .gmii_isolate          (iso),
        .configuration_vector  (5'b0),
        .an_adv_config_vector  (16'h0021),
        .an_restart_config     (1'b0),
        .speed_is_10_100       (1'b0),
        .speed_is_100          (1'b0),
        .status_vector         (status),
        .reset                 (!power[22]),
        .signal_detect         (1'b1)
    );
    (* ASYNC_REG="TRUE" *) reg [3:0] ready = 0;
    always @(posedge clk) ready <= {ready[2:0], done && !iso && status[0]};
    udp_probe probe (
        clk,
        !ready[3],
        rx,
        dv,
        err,
        tx,
        en,
        seq,
        good,
        bad,
        returned
    );
    monitor ila (
        .clk   (clk),
        .probe0({status, good, bad, returned[7:0], seq[7:0]})
    );
endmodule
