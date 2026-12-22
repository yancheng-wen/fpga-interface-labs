module top (
    input        i_sys_clk,
    output       lmk_sclk,
    output       lmk_csn,
    inout        lmk_sdo,
    output       adc_sclk,
    inout        adc_sdi,
    output       adc_cs_n,
    output       adc_power,
    output       adc_sense,
    input  [1:0] adc_d_a_p,
    input  [1:0] adc_d_a_n,
    input  [1:0] adc_d_b_p,
    input  [1:0] adc_d_b_n,
    input  [1:0] adc_d_c_p,
    input  [1:0] adc_d_c_n,
    input  [1:0] adc_d_d_p,
    input  [1:0] adc_d_d_n,
    input        clk_dco_p,
    input        clk_dco_n,
    input        clk_fco_p,
    input        clk_fco_n,
    output       test
);
    wire locked, clk_out_200M;
    assign adc_power = 0;
    assign adc_sense = 0;
    clk_wiz_0 pll (
        .clk_in1 (i_sys_clk),
        .clk_out1(clk_out_200M),
        .reset   (1'b0),
        .locked  (locked)
    );
    reg [7:0] guard = 0;
    always @(posedge i_sys_clk) guard <= {guard[6:0], locked};
    wire rst_b_sync = guard[7];
    wire lmk_sdo_en;
    reg  o_clk_500k = 0;
    spi_lmk04828 spi_lmk04828_0 (
        .sys_clk (o_clk_500k),
        .sys_rst (~rst_b_sync),
        .lmk_sclk(lmk_sclk),
        .lmk_csn (lmk_csn),
        .lmk_sdio(lmk_sdo),
        .wr_over (lmk_sdo_en)
    );
    wire ad_wr_over;
    spi_ad9653 spi_ad9653_0 (
        .sys_clk(o_clk_500k),
        .sys_rst(~rst_b_sync),
        .cmd_en (lmk_sdo_en),
        .ad_sclk(adc_sclk),
        .ad_csn (adc_cs_n),
        .ad_sdio(adc_sdi),
        .wr_over(ad_wr_over)
    );
    wire [ 1:0] lane_fco_raw;
    wire        adc_clk_global;
    wire        adc_data_valid1;
    wire        adc_data_valid2;
    wire        adc_data_valid3;
    wire        adc_data_valid4;
    wire [15:0] adc_data_out1;
    wire [15:0] adc_data_out2;
    wire [15:0] adc_data_out3;
    wire [15:0] adc_data_out4;
    Concatenation Concatenation (
        .i_sys_clk      (i_sys_clk),
        .i_sys_rst      (~locked),
        .clk_dco_p      (clk_dco_p),
        .clk_dco_n      (clk_dco_n),
        .clk_fco_p      (clk_fco_p),
        .clk_fco_n      (clk_fco_n),
        .adc_d_a_p      (adc_d_a_p),
        .adc_d_a_n      (adc_d_a_n),
        .adc_d_b_p      (adc_d_b_p),
        .adc_d_b_n      (adc_d_b_n),
        .adc_d_c_p      (adc_d_c_p),
        .adc_d_c_n      (adc_d_c_n),
        .adc_d_d_p      (adc_d_d_p),
        .adc_d_d_n      (adc_d_d_n),
        .adc_data_valid1(adc_data_valid1),
        .adc_data_valid2(adc_data_valid2),
        .adc_data_valid3(adc_data_valid3),
        .adc_data_valid4(adc_data_valid4),
        .adc_data_out1  (adc_data_out1),
        .adc_data_out2  (adc_data_out2),
        .adc_data_out3  (adc_data_out3),
        .adc_data_out4  (adc_data_out4),
        .test_out       (test),
        .lane_fco_raw   (lane_fco_raw),
        .adc_clk_global (adc_clk_global),
        .clk_out_200M   (clk_out_200M)
    );
    monitor ila (
        .clk(adc_clk_global),
        .probe0({
            lane_fco_raw,
            adc_data_valid1,
            adc_data_out1,
            adc_data_out2,
            adc_data_out3,
            adc_data_out4
        })
    );
    reg [7:0] cnt;
    always @(posedge i_sys_clk or negedge rst_b_sync) begin
        if (~rst_b_sync) begin
            cnt        <= 8'd0;
            o_clk_500k <= 1'b0;
        end else begin
            if (cnt == 8'd199) begin
                cnt        <= 8'd0;
                o_clk_500k <= ~o_clk_500k;
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
endmodule
