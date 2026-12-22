`timescale 1ns / 1ps
module AD9680_Config (
    input  wire sys_clk,
    input  wire sys_rst,
    input  wire adc_config_en,
    output wire config_over,
    input  wire rx_sync,
    input  wire rx_sync_2,
    output wire ad9680_pwdn,
    output wire ad9680_sclk,
    output wire ad9680_csn,
    inout  tri  ad9680_sdio,
    output wire ad9680_pwdn_2,
    output wire ad9680_sclk_2,
    output wire ad9680_csn_2,
    inout  tri  ad9680_sdio_2,
    output      sync_lost_rst
);
    wire         cmd_ready;
    wire         cmd_en;
    wire [01:00] cmd_data;
    wire [14:00] rd_addr;
    wire         wr_over;
    wire         status_en;
    wire [07:00] status_reg;
    spi_ad9680 u_spi_ad9680 (
        .sys_clk    (sys_clk),
        .sys_rst    (sys_rst),
        .cmd_ready  (cmd_ready),
        .cmd_en     (cmd_en),
        .cmd_data   (cmd_data),
        .rd_addr    (rd_addr),
        .wr_over    (wr_over),
        .status_en  (status_en),
        .status_reg (status_reg),
        .ad9680_pwdn(ad9680_pwdn),
        .ad9680_sclk(ad9680_sclk),
        .ad9680_csn (ad9680_csn),
        .ad9680_sdio(ad9680_sdio)
    );
    spi_ad9680 u_spi_ad9680_2 (
        .sys_clk    (sys_clk),
        .sys_rst    (sys_rst),
        .cmd_ready  (),
        .cmd_en     (cmd_en),
        .cmd_data   (cmd_data),
        .rd_addr    (rd_addr),
        .wr_over    (),
        .status_en  (),
        .status_reg (),
        .ad9680_pwdn(ad9680_pwdn_2),
        .ad9680_sclk(ad9680_sclk_2),
        .ad9680_csn (ad9680_csn_2),
        .ad9680_sdio(ad9680_sdio_2)
    );
    control_ad9680 u_control_ad9680 (
        .sys_clk      (sys_clk),
        .sys_rst      (sys_rst),
        .rx_sync      (rx_sync),
        .rx_sync_2    (rx_sync_2),
        .adc_config_en(adc_config_en),
        .cmd_ready    (cmd_ready),
        .cmd_en       (cmd_en),
        .cmd_data     (cmd_data),
        .rd_addr      (rd_addr),
        .wr_over      (wr_over),
        .status_en    (status_en),
        .status_reg   (status_reg),
        .config_over  (config_over),
        .sync_lost_rst(sync_lost_rst)
    );
endmodule
