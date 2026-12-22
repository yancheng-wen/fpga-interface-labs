`timescale 1ns / 1ps
module top (
    input  wire       sys_clk_p,
    input  wire       sys_clk_n,
    input  wire       fpga_clk_p,
    input  wire       fpga_clk_n,
    input  wire       sysref_p,
    input  wire       sysref_n,
    input  wire       ref_a_p,
    input  wire       ref_a_n,
    input  wire       ref_b_p,
    input  wire       ref_b_n,
    input  wire [5:0] rx_a_p,
    input  wire [5:0] rx_a_n,
    input  wire [5:0] rx_b_p,
    input  wire [5:0] rx_b_n,
    output wire       adc_a_en,
    output wire       adc_a_rstb,
    output wire       adc_a_pwdn,
    output wire       adc_a_csb,
    output wire       adc_a_sclk,
    output wire       adc_b_en,
    output wire       adc_b_rstb,
    output wire       adc_b_pwdn,
    output wire       adc_b_csb,
    output wire       adc_b_sclk,
    inout  wire       adc_a_sdio,
    inout  wire       adc_b_sdio,
    output wire       sync_a_p,
    output wire       sync_a_n,
    output wire       sync_b_p,
    output wire       sync_b_n,
    output wire       lmk_en,
    output wire       lmk_reset,
    output wire       lmk_sync,
    output wire       lmk_csn,
    output wire       lmk_sclk,
    inout  wire       lmk_sdio
);
    wire sys_raw, sys_clock, ddr_sys_clk, ddr_sys_raw, clk100, clk10, mmcm_fb, mmcm_fb_buf, mmcm_locked, c100_raw, c10_raw;
    IBUFDS #(
        .DIFF_TERM ("FALSE"),
        .IOSTANDARD("LVDS")
    ) u_sys_ibuf (
        .I (sys_clk_p),
        .IB(sys_clk_n),
        .O (sys_raw)
    );
    BUFG u_sys_buf (
        .I(sys_raw),
        .O(sys_clock)
    );
    MMCME2_BASE #(
        .CLKIN1_PERIOD(5.0),
        .CLKFBOUT_MULT_F(5.0),
        .DIVCLK_DIVIDE(1),
        .CLKOUT0_DIVIDE_F(4.875),
        .CLKOUT1_DIVIDE(10),
        .CLKOUT2_DIVIDE(100)
    ) u_ctrl_mmcm (
        .CLKIN1   (sys_clock),
        .CLKFBIN  (mmcm_fb_buf),
        .RST      (1'b0),
        .PWRDWN   (1'b0),
        .CLKFBOUT (mmcm_fb),
        .CLKFBOUTB(),
        .CLKOUT0  (ddr_sys_raw),
        .CLKOUT0B (),
        .CLKOUT1  (c100_raw),
        .CLKOUT1B (),
        .CLKOUT2  (c10_raw),
        .CLKOUT2B (),
        .CLKOUT3  (),
        .CLKOUT3B (),
        .CLKOUT4  (),
        .CLKOUT5  (),
        .CLKOUT6  (),
        .LOCKED   (mmcm_locked)
    );
    BUFG u_fb (
        .I(mmcm_fb),
        .O(mmcm_fb_buf)
    );
    BUFG u_ddr_sys (
        .I(ddr_sys_raw),
        .O(ddr_sys_clk)
    );
    BUFG u_c100 (
        .I(c100_raw),
        .O(clk100)
    );
    BUFG u_c10 (
        .I(c10_raw),
        .O(clk10)
    );
    reg [21:0] por = 0;
    wire por_ready = &por;
    always @(posedge sys_clock) if (!por_ready) por <= por + 1;
    (* ASYNC_REG = "TRUE" *) reg [2:0] rst100 = 0;
    always @(posedge clk100 or negedge mmcm_locked)
        if (!mmcm_locked) rst100 <= 0;
        else rst100 <= {rst100[1:0], por_ready};
    wire rst_n = rst100[2];

    wire fpga_raw, word_clk, sysref_raw;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS")
    ) u_fpga_ibuf (
        .I (fpga_clk_p),
        .IB(fpga_clk_n),
        .O (fpga_raw)
    );
    BUFG u_word (
        .I(fpga_raw),
        .O(word_clk)
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS")
    ) u_sysref (
        .I (sysref_p),
        .IB(sysref_n),
        .O (sysref_raw)
    );
    wire sysref = ~sysref_raw;
    wire clocks_ready;
    wire [7:0] lock1, lock2, clock_error;
    assign lmk_en    = 1;
    assign lmk_reset = 0;
    assign lmk_sync  = 0;
    lmk_clock_control u_clocks (
        clk100,
        rst_n,
        lmk_csn,
        lmk_sclk,
        lmk_sdio,
        clocks_ready,
        clock_error,
        lock1,
        lock2
    );
    assign adc_a_en = 1;
    assign adc_b_en = 1;
    wire init_a, init_b, init_error_a, init_error_b, pll_a, pll_b;
    wire [7:0] id_a, id_b;
    wire [1:0] grade_a, grade_b;
    wire [3:0] ctrl_state_a, ctrl_state_b;
    wire [5:0] ctrl_step_a, ctrl_step_b;
    wire cfg_ready_a, cfg_ready_b, cfg_done_a, cfg_done_b, cfg_valid, cfg_write;
    wire [7:0] cfg_data, cfg_rd_a, cfg_rd_b;
    wire [12:0] cfg_addr;
    reg pattern_toggle = 0;
    reg [7:0] requested_pattern = 0;
    wire pattern_busy, pattern_ack;
    wire [7:0] pattern_error, pattern;
    adc_pattern_control u_pattern (
        clk100,
        rst_n,
        pattern_toggle,
        requested_pattern,
        cfg_ready_a,
        cfg_ready_b,
        cfg_done_a,
        cfg_done_b,
        cfg_rd_a,
        cfg_rd_b,
        cfg_valid,
        cfg_write,
        cfg_addr,
        cfg_data,
        pattern_busy,
        pattern_ack,
        pattern_error,
        pattern
    );
    ad9625_controller #(
        .CLOCK_STARTUP_DELAY_MS(100),
        .ERROR_RETRY_DELAY_CYCLES(10000000),
        .LANE_MAP_85(8'h56),
        .LANE_POWERDOWN(8'h60)
    ) u_adc_a (
        .clk              (clk100),
        .rst_n            (rst_n),
        .init_start       (clocks_ready),
        .adc_rstb         (adc_a_rstb),
        .adc_pwdn         (adc_a_pwdn),
        .adc_spi_csb      (adc_a_csb),
        .adc_spi_sclk     (adc_a_sclk),
        .adc_spi_sdio     (adc_a_sdio),
        .cfg_valid        (cfg_valid),
        .cfg_write        (cfg_write),
        .cfg_address      (cfg_addr),
        .cfg_wdata        (cfg_data),
        .cfg_ready        (cfg_ready_a),
        .cfg_done         (cfg_done_a),
        .cfg_rdata        (cfg_rd_a),
        .init_done        (init_a),
        .init_error       (init_error_a),
        .chip_id          (id_a),
        .chip_grade       (grade_a),
        .adc_pll_locked   (pll_a),
        .spi_busy         (),
        .debug_state      (ctrl_state_a),
        .debug_init_step  (ctrl_step_a),
        .debug_retry_count(),
        .debug_spi_rdata  (),
        .debug_spi_done   (),
        .debug_sdio_o     (),
        .debug_sdio_oe    (),
        .debug_sdio_i     ()
    );
    ad9625_controller #(
        .CLOCK_STARTUP_DELAY_MS(100),
        .ERROR_RETRY_DELAY_CYCLES(10000000),
        .LANE_MAP_85(8'h75),
        .LANE_POWERDOWN(8'hA0)
    ) u_adc_b (
        .clk              (clk100),
        .rst_n            (rst_n),
        .init_start       (clocks_ready),
        .adc_rstb         (adc_b_rstb),
        .adc_pwdn         (adc_b_pwdn),
        .adc_spi_csb      (adc_b_csb),
        .adc_spi_sclk     (adc_b_sclk),
        .adc_spi_sdio     (adc_b_sdio),
        .cfg_valid        (cfg_valid),
        .cfg_write        (cfg_write),
        .cfg_address      (cfg_addr),
        .cfg_wdata        (cfg_data),
        .cfg_ready        (cfg_ready_b),
        .cfg_done         (cfg_done_b),
        .cfg_rdata        (cfg_rd_b),
        .init_done        (init_b),
        .init_error       (init_error_b),
        .chip_id          (id_b),
        .chip_grade       (grade_b),
        .adc_pll_locked   (pll_b),
        .spi_busy         (),
        .debug_state      (ctrl_state_b),
        .debug_init_step  (ctrl_step_b),
        .debug_retry_count(),
        .debug_spi_rdata  (),
        .debug_spi_done   (),
        .debug_sdio_o     (),
        .debug_sdio_oe    (),
        .debug_sdio_i     ()
    );
    wire align_a, align_b, link_a, link_b, sync_a, sync_b, valid_a, valid_b, sample_error_a, sample_error_b;
    wire [191:0] data_a, data_b;
    wire [31:0] health_a, health_b;
    wire [17:0] lane_map_a, lane_map_b;
    reg receivers_enable = 0;
    always @(posedge clk100)
        if (!rst_n) receivers_enable <= 0;
        else receivers_enable <= clocks_ready && init_a && init_b && !pattern_busy;
    (* ASYNC_REG = "TRUE" *) reg [2:0] word_reset = 0;
    always @(posedge word_clk or negedge rst_n)
        if (!rst_n) word_reset <= 0;
        else word_reset <= {word_reset[1:0], 1'b1};
    adc_link #(
        .CHANNEL(0)
    ) u_link_a (
        clk100,
        word_clk,
        word_reset[2],
        receivers_enable,
        ref_a_p,
        ref_a_n,
        sysref,
        align_a && align_b,
        rx_a_p,
        rx_a_n,
        sync_a,
        align_a,
        link_a,
        data_a,
        valid_a,
        sample_error_a,
        health_a,
        lane_map_a
    );
    adc_link #(
        .CHANNEL(1)
    ) u_link_b (
        clk100,
        word_clk,
        word_reset[2],
        receivers_enable,
        ref_b_p,
        ref_b_n,
        sysref,
        align_a && align_b,
        rx_b_p,
        rx_b_n,
        sync_b,
        align_b,
        link_b,
        data_b,
        valid_b,
        sample_error_b,
        health_b,
        lane_map_b
    );
    wire pair_sync;
    jesd_pair_sync u_pair_sync (
        word_clk,
        word_reset[2],
        sysref,
        sync_a,
        sync_b,
        pair_sync
    );
    OBUFDS #(
        .IOSTANDARD("LVDS")
    ) u_sa (
        .I (pair_sync),
        .O (sync_a_p),
        .OB(sync_a_n)
    );
    OBUFDS #(
        .IOSTANDARD("LVDS")
    ) u_sb (
        .I (pair_sync),
        .O (sync_b_p),
        .OB(sync_b_n)
    );
    monitor ila (
        .clk   (word_clk),
        .probe0({link_a, link_b, valid_a, valid_b, pair_sync, data_a, data_b})
    );
endmodule
