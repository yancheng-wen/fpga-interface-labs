module top (
    output lmk_en,
    output lmk_reset,
    output lmk_sync,
    output lmk_csn,
    output lmk_sclk,
    inout  lmk_sdio,
    input  sys_clk_p,
    input  sys_clk_n,
    input  ref_sfp_p,
    input  ref_sfp_n,
    input  sfp_rx_p,
    input  sfp_rx_n,
    output sfp_tx_p,
    output sfp_tx_n,
    output sfp_tx_disable,
    output sfp_en,
    output sfp_tx_rate,
    output sfp_rx_rate
);
    wire c200, fb, raw, dclk, locked, clk, done, core_rst;
    IBUFDS ib (
        .I (sys_clk_p),
        .IB(sys_clk_n),
        .O (c200)
    );
    PLLE2_BASE #(
        .CLKIN1_PERIOD (5.0),
        .CLKFBOUT_MULT (5),
        .CLKOUT0_DIVIDE(10)
    ) pll (
        .CLKIN1  (c200),
        .CLKFBIN (fb),
        .CLKFBOUT(fb),
        .CLKOUT0 (raw),
        .LOCKED  (locked),
        .RST     (1'b0),
        .PWRDWN  (1'b0)
    );
    BUFG buf100 (
        .I(raw),
        .O(dclk)
    );
    reg [15:0] hold = 0;

    always @(posedge dclk)
        if (!locked) hold <= 0;
        else if (!hold[15]) hold <= hold + 1'b1;
    wire clocks_ready;
    assign lmk_en    = 1;
    assign lmk_reset = 0;
    assign lmk_sync  = 0;
    lmk_clock_control clocks (
        .clk  (dclk),
        .rst_n(hold[15]),
        .csn  (lmk_csn),
        .sclk (lmk_sclk),
        .sdio (lmk_sdio),
        .ready(clocks_ready)
    );

    // Give the reference clock 20 ms to settle before releasing the PHY.
    wire clk_100m = dclk;
    wire coreclk, resetdone_out, qplllock_out, block_lock;
    wire [7:0] pcspma_status;
    wire [25:0] tx_statistics_vector;
    wire tx_statistics_valid;
    reg [21:0] settle = 0;

    always @(posedge dclk)
        if (!hold[15] || !clocks_ready) settle <= 0;
        else if (settle < 2000000) settle <= settle + 1'b1;
    wire phy_reset = settle < 2000000;
    // Each status bit crosses alone. Do not combine asynchronous reset sources.
    (* ASYNC_REG="TRUE" *) reg [3:0] mgmt = 0, run = 0;

    always @(posedge dclk) mgmt <= {mgmt[2:0], resetdone_out};

    always @(posedge coreclk) run <= {run[2:0], !phy_reset};
    wire s_axi_reset = phy_reset || !mgmt[3], core_reset = !run[3] || !resetdone_out;
    (* ASYNC_REG="TRUE" *) reg [2:0] link = 0;

    always @(posedge coreclk) link <= {link[1:0], block_lock};
    assign sfp_en      = 1;
    assign sfp_tx_rate = 1;
    assign sfp_rx_rate = 1;
    wire sfp_refclk_p = ref_sfp_p, sfp_refclk_n = ref_sfp_n;
    wire mac_tx_valid, mac_tx_ready, mac_tx_last;
    wire mac_tx_user = 0;
    wire mac_rx_valid, mac_rx_user, mac_rx_last, rx_space;
    wire [63:0] mac_tx_data, mac_rx_data;
    wire [7:0] mac_tx_keep, mac_rx_keep;
    wire [31:0] seq;
    // Keep the data path in reset until the PHY is ready. The AXI-Lite bus
    // must be able to run before block lock has been established.
    reg started = 0;

    always @(posedge coreclk)
        if (core_reset) started <= 0;
        else if (link[2]) started <= 1;
    udp_source src (
        coreclk,
        !started || core_reset,
        mac_tx_ready,
        mac_tx_data,
        mac_tx_keep,
        mac_tx_valid,
        mac_tx_last,
        seq
    );
    wire [10:0] s_axi_awaddr;
    wire s_axi_awvalid, s_axi_awready;
    wire [31:0] s_axi_wdata;
    wire s_axi_wvalid, s_axi_wready;
    wire [1:0] s_axi_bresp;
    wire s_axi_bvalid, s_axi_bready;
    wire [10:0] s_axi_araddr;
    wire s_axi_arvalid, s_axi_arready;
    wire [31:0] s_axi_rdata;
    wire [ 1:0] s_axi_rresp;
    wire s_axi_rvalid, s_axi_rready;

    wire s_axis_tx_tvalid, s_axis_tx_tready, s_axis_tx_tlast;
    wire [63:0] s_axis_tx_tdata;
    wire [ 7:0] s_axis_tx_tkeep;
    axis_data_fifo_0 u_tx_packet_fifo (
        .s_axis_aresetn(~core_reset),
        .s_axis_aclk   (coreclk),
        .s_axis_tvalid (mac_tx_valid),
        .s_axis_tready (mac_tx_ready),
        .s_axis_tdata  (mac_tx_data),
        .s_axis_tkeep  (mac_tx_keep),
        .s_axis_tlast  (mac_tx_last),
        .s_axis_tuser  (mac_tx_user),
        .m_axis_tvalid (s_axis_tx_tvalid),
        .m_axis_tready (s_axis_tx_tready),
        .m_axis_tdata  (s_axis_tx_tdata),
        .m_axis_tkeep  (s_axis_tx_tkeep),
        .m_axis_tlast  (s_axis_tx_tlast),
        .m_axis_tuser  ()
    );

    wire m_axis_rx_tvalid, m_axis_rx_tuser, m_axis_rx_tlast;
    wire [63:0] m_axis_rx_tdata;
    wire [ 7:0] m_axis_rx_tkeep;
    axis_data_fifo_0 u_rx_packet_fifo (
        .s_axis_aresetn(~core_reset),
        .s_axis_aclk   (coreclk),
        .s_axis_tvalid (m_axis_rx_tvalid),
        .s_axis_tready (rx_space),
        .s_axis_tdata  (m_axis_rx_tdata),
        .s_axis_tkeep  (m_axis_rx_tkeep),
        .s_axis_tlast  (m_axis_rx_tlast),
        .s_axis_tuser  (m_axis_rx_tuser),
        .m_axis_tvalid (mac_rx_valid),
        .m_axis_tready (1'b1),
        .m_axis_tdata  (mac_rx_data),
        .m_axis_tkeep  (mac_rx_keep),
        .m_axis_tlast  (mac_rx_last),
        .m_axis_tuser  (mac_rx_user)
    );

    net10 u_10g_mac_pcs (
        .coreclk_out           (coreclk),
        .areset_datapathclk_out(),
        .refclk_p              (sfp_refclk_p),
        .refclk_n              (sfp_refclk_n),
        .dclk                  (clk_100m),
        .reset                 (phy_reset),
        .resetdone_out         (resetdone_out),
        .reset_counter_done_out(),
        .qplllock_out          (qplllock_out),
        .qplloutclk_out        (),
        .qplloutrefclk_out     (),
        .txusrclk_out          (),
        .txusrclk2_out         (),
        .gttxreset_out         (),
        .gtrxreset_out         (),
        .txuserrdy_out         (),
        .rxrecclk_out          (),
        .tx_ifg_delay          (8'd0),
        .tx_statistics_vector  (tx_statistics_vector),
        .tx_statistics_valid   (tx_statistics_valid),
        .rx_statistics_vector  (),
        .rx_statistics_valid   (),
        .s_axis_pause_tdata    (16'd0),
        .s_axis_pause_tvalid   (1'b0),
        .tx_axis_aresetn       (~core_reset),
        .s_axis_tx_tdata       (s_axis_tx_tdata),
        .s_axis_tx_tvalid      (s_axis_tx_tvalid),
        .s_axis_tx_tlast       (s_axis_tx_tlast),
        .s_axis_tx_tuser       (1'b0),
        .s_axis_tx_tkeep       (s_axis_tx_tkeep),
        .s_axis_tx_tready      (s_axis_tx_tready),
        .rx_axis_aresetn       (~core_reset),
        .m_axis_rx_tdata       (m_axis_rx_tdata),
        .m_axis_rx_tkeep       (m_axis_rx_tkeep),
        .m_axis_rx_tvalid      (m_axis_rx_tvalid),
        .m_axis_rx_tuser       (m_axis_rx_tuser),
        .m_axis_rx_tlast       (m_axis_rx_tlast),
        .s_axi_aclk            (clk_100m),
        .s_axi_aresetn         (~s_axi_reset),
        .s_axi_awaddr          (s_axi_awaddr),
        .s_axi_awvalid         (s_axi_awvalid),
        .s_axi_awready         (s_axi_awready),
        .s_axi_wdata           (s_axi_wdata),
        .s_axi_wvalid          (s_axi_wvalid),
        .s_axi_wready          (s_axi_wready),
        .s_axi_bresp           (s_axi_bresp),
        .s_axi_bvalid          (s_axi_bvalid),
        .s_axi_bready          (s_axi_bready),
        .s_axi_araddr          (s_axi_araddr),
        .s_axi_arvalid         (s_axi_arvalid),
        .s_axi_arready         (s_axi_arready),
        .s_axi_rdata           (s_axi_rdata),
        .s_axi_rresp           (s_axi_rresp),
        .s_axi_rvalid          (s_axi_rvalid),
        .s_axi_rready          (s_axi_rready),
        .xgmacint              (),
        .txp                   (sfp_tx_p),
        .txn                   (sfp_tx_n),
        .rxp                   (sfp_rx_p),
        .rxn                   (sfp_rx_n),
        .sim_speedup_control   (1'b0),
        .signal_detect         (1'b1),
        .tx_fault              (1'b0),
        .tx_disable            (sfp_tx_disable),
        .pcspma_status         (pcspma_status)
    );

    net10_axi_lite_sm u_axi_lite_controller (
        .s_axi_aclk            (clk_100m),
        .s_axi_reset           (s_axi_reset),
        .pcs_loopback          (1'b0),
        .enable_vlan           (1'b0),
        .enable_custom_preamble(1'b0),
        .block_lock            (block_lock),
        .enable_gen            (),
        .s_axi_awaddr          (s_axi_awaddr),
        .s_axi_awvalid         (s_axi_awvalid),
        .s_axi_awready         (s_axi_awready),
        .s_axi_wdata           (s_axi_wdata),
        .s_axi_wvalid          (s_axi_wvalid),
        .s_axi_wready          (s_axi_wready),
        .s_axi_bresp           (s_axi_bresp),
        .s_axi_bvalid          (s_axi_bvalid),
        .s_axi_bready          (s_axi_bready),
        .s_axi_araddr          (s_axi_araddr),
        .s_axi_arvalid         (s_axi_arvalid),
        .s_axi_arready         (s_axi_arready),
        .s_axi_rdata           (s_axi_rdata),
        .s_axi_rresp           (s_axi_rresp),
        .s_axi_rvalid          (s_axi_rvalid),
        .s_axi_rready          (s_axi_rready)
    );

    // The PC returns the 32-byte payload to port 5000.
    wire [15:0] reply_count;
    wire [11:0] echo_seq;
    wire echo_ok;
    reg overflow = 0;

    always @(posedge coreclk)
        if (core_reset) overflow <= 0;
        else if (m_axis_rx_tvalid && !rx_space) overflow <= 1;
    echo_check check_rx (
        coreclk,
        core_reset,
        mac_rx_data,
        mac_rx_keep,
        mac_rx_valid,
        mac_rx_last,
        mac_rx_user,
        reply_count,
        echo_seq,
        echo_ok
    );
    monitor ila (
        .clk(coreclk),
        .probe0({
            link[2],
            overflow,
            mac_rx_valid,
            echo_ok,
            reply_count,
            echo_seq,
            pcspma_status,
            run[3],
            mac_tx_valid,
            mac_tx_ready,
            mac_tx_last,
            mac_tx_keep,
            seq[11:0]
        })
    );
endmodule
