`timescale 1ns / 1ps
module adc_link #(
    parameter CHANNEL = 0
) (
    input  wire         ctrl_clk,
    input  wire         word_clk,
    input  wire         rst_n,
    input  wire         enable,
    input  wire         ref_p,
    input  wire         ref_n,
    input  wire         sysref,
    input  wire         pair_align_ready,
    input  wire [  5:0] rx_p,
    input  wire [  5:0] rx_n,
    output wire         sync_request,
    output wire         align_ready,
    output wire         link_up,
    output wire [191:0] sample_data,
    output wire         sample_valid,
    output wire         sample_error,
    output wire [ 31:0] health,
    output wire [ 17:0] lid_map
);
    wire gt_refclk;
    IBUFDS_GTE2 u_ref (
        .I    (ref_p),
        .IB   (ref_n),
        .CEB  (1'b0),
        .O    (gt_refclk),
        .ODIV2()
    );
    (* ASYNC_REG = "TRUE" *) reg [1:0] en_sync = 0;
    reg [12:0] hold_count = 0;
    reg [24:0] phy_watchdog = 0;
    reg [12:0] retry_hold = 0;
    reg retry = 0;
    reg phy_reset = 1;
    wire [1:0] qpll_lock;
    wire rx_reset_done;
    (* ASYNC_REG = "TRUE" *) reg [2:0] phy_meta = 0, phy_sync = 0;
    wire phy_ready = &phy_sync;
    always @(posedge word_clk or negedge rst_n) begin
        if (!rst_n) begin
            en_sync      <= 0;
            hold_count   <= 0;
            phy_meta     <= 0;
            phy_sync     <= 0;
            phy_watchdog <= 0;
            retry_hold   <= 0;
            retry        <= 0;
            phy_reset    <= 1;
        end else begin
            phy_reset <= !en_sync[1] || !(&hold_count) || retry;
            en_sync   <= {en_sync[0], enable};
            phy_meta  <= {qpll_lock, rx_reset_done};
            phy_sync  <= phy_meta;
            if (!en_sync[1]) begin
                hold_count   <= 0;
                phy_watchdog <= 0;
                retry        <= 0;
                retry_hold   <= 0;
            end else begin
                if (!(&hold_count)) hold_count <= hold_count + 1'b1;
                if (retry) begin
                    if (&retry_hold) begin
                        retry_hold <= 0;
                        retry      <= 0;
                    end else retry_hold <= retry_hold + 1'b1;
                end else if (phy_ready) phy_watchdog <= 0;
                else if (phy_watchdog == 1562500 - 1) begin
                    retry        <= 1;
                    phy_watchdog <= 0;
                end else phy_watchdog <= phy_watchdog + 1'b1;
            end
        end
    end
    wire [191:0] phy_data, link_data;
    wire [23:0] phy_char, phy_disp, phy_table, link_error;
    wire comma_align, link_valid;
    generate
        if (CHANNEL == 0) begin : g_a
            ad9625_phy u_phy (
                .tx_sys_reset           (1'b1),
                .rx_sys_reset           (phy_reset),
                .tx_reset_gt            (1'b1),
                .rx_reset_gt            (phy_reset),
                .tx_reset_done          (),
                .rx_reset_done          (rx_reset_done),
                .cpll_refclk            (1'b0),
                .qpll_refclk            (gt_refclk),
                .common0_qpll_lock_out  (qpll_lock[0]),
                .common0_qpll_refclk_out(),
                .common0_qpll_clk_out   (),
                .common1_qpll_lock_out  (qpll_lock[1]),
                .common1_qpll_refclk_out(),
                .common1_qpll_clk_out   (),
                .rxencommaalign         (comma_align),
                .tx_core_clk            (word_clk),
                .txoutclk               (),
                .rx_core_clk            (word_clk),
                .rxoutclk               (),
                .drpclk                 (ctrl_clk),
                .gt_prbssel             (3'b000),
                .gt0_txcharisk          (4'd0),
                .gt0_txdata             (32'd0),
                .gt0_rxdata             (phy_data[0+:32]),
                .gt0_rxcharisk          (phy_char[0+:4]),
                .gt0_rxdisperr          (phy_disp[0+:4]),
                .gt0_rxnotintable       (phy_table[0+:4]),
                .gt1_txcharisk          (4'd0),
                .gt1_txdata             (32'd0),
                .gt1_rxdata             (phy_data[32+:32]),
                .gt1_rxcharisk          (phy_char[4+:4]),
                .gt1_rxdisperr          (phy_disp[4+:4]),
                .gt1_rxnotintable       (phy_table[4+:4]),
                .gt2_txcharisk          (4'd0),
                .gt2_txdata             (32'd0),
                .gt2_rxdata             (phy_data[64+:32]),
                .gt2_rxcharisk          (phy_char[8+:4]),
                .gt2_rxdisperr          (phy_disp[8+:4]),
                .gt2_rxnotintable       (phy_table[8+:4]),
                .gt3_txcharisk          (4'd0),
                .gt3_txdata             (32'd0),
                .gt3_rxdata             (phy_data[96+:32]),
                .gt3_rxcharisk          (phy_char[12+:4]),
                .gt3_rxdisperr          (phy_disp[12+:4]),
                .gt3_rxnotintable       (phy_table[12+:4]),
                .gt4_txcharisk          (4'd0),
                .gt4_txdata             (32'd0),
                .gt4_rxdata             (phy_data[128+:32]),
                .gt4_rxcharisk          (phy_char[16+:4]),
                .gt4_rxdisperr          (phy_disp[16+:4]),
                .gt4_rxnotintable       (phy_table[16+:4]),
                .gt5_txcharisk          (4'd0),
                .gt5_txdata             (32'd0),
                .gt5_rxdata             (phy_data[160+:32]),
                .gt5_rxcharisk          (phy_char[20+:4]),
                .gt5_rxdisperr          (phy_disp[20+:4]),
                .gt5_rxnotintable       (phy_table[20+:4]),
                .rxn_in                 (rx_n),
                .rxp_in                 (rx_p),
                .txn_out                (),
                .txp_out                ()
            );
        end else begin : g_b
            ad9625_phy_b u_phy (
                .tx_sys_reset           (1'b1),
                .rx_sys_reset           (phy_reset),
                .tx_reset_gt            (1'b1),
                .rx_reset_gt            (phy_reset),
                .tx_reset_done          (),
                .rx_reset_done          (rx_reset_done),
                .cpll_refclk            (1'b0),
                .qpll_refclk            (gt_refclk),
                .common0_qpll_lock_out  (qpll_lock[0]),
                .common0_qpll_refclk_out(),
                .common0_qpll_clk_out   (),
                .common1_qpll_lock_out  (qpll_lock[1]),
                .common1_qpll_refclk_out(),
                .common1_qpll_clk_out   (),
                .rxencommaalign         (comma_align),
                .tx_core_clk            (word_clk),
                .txoutclk               (),
                .rx_core_clk            (word_clk),
                .rxoutclk               (),
                .drpclk                 (ctrl_clk),
                .gt_prbssel             (3'b000),
                .gt0_txcharisk          (4'd0),
                .gt0_txdata             (32'd0),
                .gt0_rxdata             (phy_data[0+:32]),
                .gt0_rxcharisk          (phy_char[0+:4]),
                .gt0_rxdisperr          (phy_disp[0+:4]),
                .gt0_rxnotintable       (phy_table[0+:4]),
                .gt1_txcharisk          (4'd0),
                .gt1_txdata             (32'd0),
                .gt1_rxdata             (phy_data[32+:32]),
                .gt1_rxcharisk          (phy_char[4+:4]),
                .gt1_rxdisperr          (phy_disp[4+:4]),
                .gt1_rxnotintable       (phy_table[4+:4]),
                .gt2_txcharisk          (4'd0),
                .gt2_txdata             (32'd0),
                .gt2_rxdata             (phy_data[64+:32]),
                .gt2_rxcharisk          (phy_char[8+:4]),
                .gt2_rxdisperr          (phy_disp[8+:4]),
                .gt2_rxnotintable       (phy_table[8+:4]),
                .gt3_txcharisk          (4'd0),
                .gt3_txdata             (32'd0),
                .gt3_rxdata             (phy_data[96+:32]),
                .gt3_rxcharisk          (phy_char[12+:4]),
                .gt3_rxdisperr          (phy_disp[12+:4]),
                .gt3_rxnotintable       (phy_table[12+:4]),
                .gt4_txcharisk          (4'd0),
                .gt4_txdata             (32'd0),
                .gt4_rxdata             (phy_data[128+:32]),
                .gt4_rxcharisk          (phy_char[16+:4]),
                .gt4_rxdisperr          (phy_disp[16+:4]),
                .gt4_rxnotintable       (phy_table[16+:4]),
                .gt5_txcharisk          (4'd0),
                .gt5_txdata             (32'd0),
                .gt5_rxdata             (phy_data[160+:32]),
                .gt5_rxcharisk          (phy_char[20+:4]),
                .gt5_rxdisperr          (phy_disp[20+:4]),
                .gt5_rxnotintable       (phy_table[20+:4]),
                .rxn_in                 (rx_n),
                .rxp_in                 (rx_p),
                .txn_out                (),
                .txp_out                ()
            );
        end
    endgenerate
    wire [2:0] state;
    wire sysref_seen, align_overflow, ilas_bad;
    wire [15:0] ilas_reason;
    ad9625_jesd_link_rx #(
        .LANES (6),
        .NPRIME(12)
    ) u_link (
        .clk                    (word_clk),
        .rst                    (phy_reset),
        .phy_ready              (phy_ready),
        .sysref                 (sysref),
        .pair_align_ready       (pair_align_ready),
        .phy_data               (phy_data),
        .phy_charisk            (phy_char),
        .phy_disperr            (phy_disp),
        .phy_notintable         (phy_table),
        .sync_n                 (sync_request),
        .comma_align            (comma_align),
        .rx_tdata               (link_data),
        .rx_tvalid              (link_valid),
        .rx_frame_error         (link_error),
        .link_up                (link_up),
        .debug_state            (state),
        .debug_sysref_seen      (sysref_seen),
        .debug_align_locked     (align_ready),
        .debug_align_overflow   (align_overflow),
        .debug_ilas_bad         (ilas_bad),
        .debug_aligned_valid    (),
        .debug_data_error_count (),
        .debug_aligned_data     (),
        .debug_ilas_word_count  (),
        .debug_ilas_error_reason(ilas_reason),
        .debug_lane_lid_map     (lid_map)
    );
    ad9625_transport_unpack #(
        .ERROR_LEADS_DATA(0)
    ) u_unpack (
        .clk           (word_clk),
        .rst_n         (rst_n && !phy_reset),
        .rx_tdata      (link_data),
        .rx_tvalid     (link_valid),
        .rx_frame_error(link_error),
        .sample_data   (sample_data),
        .sample_valid  (sample_valid),
        .sample_error  (sample_error)
    );
    assign health = {
        ilas_reason,
        3'd0,
        phy_ready,
        phy_sync[2:1],
        phy_sync[0],
        align_overflow,
        ilas_bad,
        sysref_seen,
        align_ready,
        state,
        sync_request,
        link_valid
    };
    ila_adc_jesd u_ila (
        .clk    (word_clk),
        .probe0 (link_up),
        .probe1 (sample_valid),
        .probe2 (sample_error),
        .probe3 (sample_data[0+:12]),
        .probe4 (sample_data[12+:12]),
        .probe5 (sample_data[24+:12]),
        .probe6 (sample_data[36+:12]),
        .probe7 (sample_data[48+:12]),
        .probe8 (sample_data[60+:12]),
        .probe9 (sample_data[72+:12]),
        .probe10(sample_data[84+:12]),
        .probe11(sample_data[96+:12]),
        .probe12(sample_data[108+:12]),
        .probe13(sample_data[120+:12]),
        .probe14(sample_data[132+:12]),
        .probe15(sample_data[144+:12]),
        .probe16(sample_data[156+:12]),
        .probe17(sample_data[168+:12]),
        .probe18(sample_data[180+:12]),
        .probe19(link_valid),
        .probe20(sync_request),
        .probe21(health[23:0])
    );
endmodule
