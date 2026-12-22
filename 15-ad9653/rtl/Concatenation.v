`timescale 1ns / 1ns
module Concatenation (
    input              i_sys_clk,
    input              i_sys_rst,
    input              clk_out_200M,
    input              clk_dco_p,
    input              clk_dco_n,
    input              clk_fco_p,
    input              clk_fco_n,
    input       [ 1:0] adc_d_a_p,
    input       [ 1:0] adc_d_a_n,
    input       [ 1:0] adc_d_b_p,
    input       [ 1:0] adc_d_b_n,
    input       [ 1:0] adc_d_c_p,
    input       [ 1:0] adc_d_c_n,
    input       [ 1:0] adc_d_d_p,
    input       [ 1:0] adc_d_d_n,
    output wire        adc_data_valid1,
    output wire        adc_data_valid2,
    output wire        adc_data_valid3,
    output wire        adc_data_valid4,
    output wire [15:0] adc_data_out1,
    output wire [15:0] adc_data_out2,
    output wire [15:0] adc_data_out3,
    output wire [15:0] adc_data_out4,
    output wire        test_out,
    output wire [ 1:0] lane_fco_raw,
    output wire        adc_clk_global
);
    wire [4:0] vio_tap_a0, vio_tap_a1;
    wire [4:0] vio_tap_b0, vio_tap_b1;
    wire [4:0] vio_tap_c0, vio_tap_c1;
    wire [4:0] vio_tap_d0, vio_tap_d1;
    wire [4:0] vio_tap_dco, vio_tap_fco;
    wire [1:0] adc_d_a_delay;
    wire [1:0] adc_d_b_delay;
    wire [1:0] adc_d_c_delay;
    wire [1:0] adc_d_d_delay;
    wire clk_dco_ibuf;
    wire clk_fco_ibuf;
    wire clk_dco_delayed;
    wire clk_fco_delayed;
    wire adc_clk_io;
    wire adc_clk_logic;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_dco (
        .I (clk_dco_p),
        .IB(clk_dco_n),
        .O (clk_dco_ibuf)
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_fco (
        .I (clk_fco_p),
        .IB(clk_fco_n),
        .O (clk_fco_ibuf)
    );
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .SRTYPE("ASYNC")
    ) u_iddr_fco (
        .Q1(lane_fco_raw[0]),
        .Q2(lane_fco_raw[1]),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (clk_fco_delayed),
        .R (1'b0),
        .S (1'b0)
    );
    wire [1:0] adc_d_b;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_b1 (
        .I (adc_d_b_p[1]),
        .IB(adc_d_b_n[1]),
        .O (adc_d_b[1])
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_b0 (
        .I (adc_d_b_p[0]),
        .IB(adc_d_b_n[0]),
        .O (adc_d_b[0])
    );
    wire adcb0_pos;
    wire adcb0_neg;
    wire adcb1_pos;
    wire adcb1_neg;
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_b0 (
        .Q1(adcb0_pos),
        .Q2(adcb0_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (~adc_d_b_delay[0]),
        .R (1'b0),
        .S (1'b0)
    );
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_b1 (
        .Q1(adcb1_pos),
        .Q2(adcb1_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_b_delay[1]),
        .R (1'b0),
        .S (1'b0)
    );
    wire [1:0] adc_d_a;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_a1 (
        .I (adc_d_a_p[1]),
        .IB(adc_d_a_n[1]),
        .O (adc_d_a[1])
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_a0 (
        .I (adc_d_a_p[0]),
        .IB(adc_d_a_n[0]),
        .O (adc_d_a[0])
    );
    wire adca0_pos;
    wire adca0_neg;
    wire adca1_pos;
    wire adca1_neg;
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_a0 (
        .Q1(adca0_pos),
        .Q2(adca0_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_a_delay[0]),
        .R (1'b0),
        .S (1'b0)
    );
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_a1 (
        .Q1(adca1_pos),
        .Q2(adca1_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_a_delay[1]),
        .R (1'b0),
        .S (1'b0)
    );
    wire [1:0] adc_d_c;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_c1 (
        .I (adc_d_c_p[1]),
        .IB(adc_d_c_n[1]),
        .O (adc_d_c[1])
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_c0 (
        .I (adc_d_c_p[0]),
        .IB(adc_d_c_n[0]),
        .O (adc_d_c[0])
    );
    wire adcc0_pos;
    wire adcc0_neg;
    wire adcc1_pos;
    wire adcc1_neg;
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_c0 (
        .Q1(adcc0_pos),
        .Q2(adcc0_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_c_delay[0]),
        .R (1'b0),
        .S (1'b0)
    );
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_c1 (
        .Q1(adcc1_pos),
        .Q2(adcc1_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_c_delay[1]),
        .R (1'b0),
        .S (1'b0)
    );
    wire [1:0] adc_d_d;
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_d1 (
        .I (adc_d_d_p[1]),
        .IB(adc_d_d_n[1]),
        .O (adc_d_d[1])
    );
    IBUFDS #(
        .DIFF_TERM ("TRUE"),
        .IOSTANDARD("LVDS_25")
    ) u_ibuf_data_d0 (
        .I (adc_d_d_p[0]),
        .IB(adc_d_d_n[0]),
        .O (adc_d_d[0])
    );
    wire adcd0_pos;
    wire adcd0_neg;
    wire adcd1_pos;
    wire adcd1_neg;
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_d0 (
        .Q1(adcd0_pos),
        .Q2(adcd0_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (adc_d_d_delay[0]),
        .R (1'b0),
        .S (1'b0)
    );
    IDDR #(
        .DDR_CLK_EDGE("SAME_EDGE_PIPELINED"),
        .INIT_Q1(1'b0),
        .INIT_Q2(1'b0),
        .SRTYPE("SYNC")
    ) IDDR_inst_d1 (
        .Q1(adcd1_pos),
        .Q2(adcd1_neg),
        .C (adc_clk_io),
        .CE(1'b1),
        .D (~adc_d_d_delay[1]),
        .R (1'b0),
        .S (1'b0)
    );
    wire idelay_rdy;
    (* ASYNC_REG="TRUE",SHREG_EXTRACT="NO" *) reg [15:0] ref_reset = 16'hffff;
    always @(posedge clk_out_200M or posedge i_sys_rst)
        if (i_sys_rst) ref_reset <= 16'hffff;
        else ref_reset <= {ref_reset[14:0], 1'b0};
    (* ASYNC_REG="TRUE" *) reg [2:0] ready = 0;
    always @(posedge adc_clk_global) ready <= {ready[1:0], idelay_rdy};
    word_align ch1 (
        adc_clk_global,
        !ready[2],
        lane_fco_raw,
        {adca1_pos, adca1_neg},
        {adca0_pos, adca0_neg},
        adc_data_out1,
        adc_data_valid1
    );
    word_align ch2 (
        adc_clk_global,
        !ready[2],
        lane_fco_raw,
        {adcb1_pos, adcb1_neg},
        {adcb0_pos, adcb0_neg},
        adc_data_out2,
        adc_data_valid2
    );
    word_align ch3 (
        adc_clk_global,
        !ready[2],
        lane_fco_raw,
        {adcc1_pos, adcc1_neg},
        {adcc0_pos, adcc0_neg},
        adc_data_out3,
        adc_data_valid3
    );
    word_align ch4 (
        adc_clk_global,
        !ready[2],
        lane_fco_raw,
        {adcd1_pos, adcd1_neg},
        {adcd0_pos, adcd0_neg},
        adc_data_out4,
        adc_data_valid4
    );
    assign test_out = idelay_rdy;
    wire [9:0] vio_load_vec;
    IDELAYCTRL #(
        .SIM_DEVICE("7SERIES")
    ) IDELAYCTRL_inst (
        .RDY   (idelay_rdy),
        .REFCLK(clk_out_200M),
        .RST   (ref_reset[15])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d2)
    ) dataA0 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_a[0]),
        .data_out   (adc_d_a_delay[0]),
        .i_tap_value(vio_tap_a0),
        .i_tap_load (vio_load_vec[0])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d2)
    ) dataA1 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_a[1]),
        .data_out   (adc_d_a_delay[1]),
        .i_tap_value(vio_tap_a1),
        .i_tap_load (vio_load_vec[1])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d2)
    ) dataB0 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_b[0]),
        .data_out   (adc_d_b_delay[0]),
        .i_tap_value(vio_tap_b0),
        .i_tap_load (vio_load_vec[2])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d1)
    ) dataB1 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_b[1]),
        .data_out   (adc_d_b_delay[1]),
        .i_tap_value(vio_tap_b1),
        .i_tap_load (vio_load_vec[3])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d1)
    ) dataC0 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_c[0]),
        .data_out   (adc_d_c_delay[0]),
        .i_tap_value(vio_tap_c0),
        .i_tap_load (vio_load_vec[4])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d0)
    ) dataC1 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_c[1]),
        .data_out   (adc_d_c_delay[1]),
        .i_tap_value(vio_tap_c1),
        .i_tap_load (vio_load_vec[5])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d1)
    ) dataD0 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_d[0]),
        .data_out   (adc_d_d_delay[0]),
        .i_tap_value(vio_tap_d0),
        .i_tap_load (vio_load_vec[6])
    );
    adc_data_delay #(
        .IDELAY_VALUE('d1)
    ) dataD1 (
        .clk_200m   (clk_out_200M),
        .data_in    (adc_d_d[1]),
        .data_out   (adc_d_d_delay[1]),
        .i_tap_value(vio_tap_d1),
        .i_tap_load (vio_load_vec[7])
    );
    wire adc_clk_in;
    IDELAYE2 #(
        .CINVCTRL_SEL         ("FALSE"),
        .DELAY_SRC            ("IDATAIN"),
        .HIGH_PERFORMANCE_MODE("TRUE"),
        .IDELAY_TYPE          ("VAR_LOAD"),
        .IDELAY_VALUE         ('d2),
        .REFCLK_FREQUENCY     (200.0),
        .SIGNAL_PATTERN       ("CLOCK")
    ) u_delay_dco (
        .IDATAIN   (clk_dco_ibuf),
        .DATAOUT   (clk_dco_delayed),
        .C         (clk_out_200M),
        .CE        (1'b0),
        .INC       (1'b0),
        .LD        (vio_load_vec[8]),
        .REGRST    (1'b0),
        .CNTVALUEIN(vio_tap_dco),
        .DATAIN    (1'b0),
        .LDPIPEEN  (1'b0),
        .CINVCTRL  (1'b0)
    );
    wire adc_frame_clk;
    IDELAYE2 #(
        .CINVCTRL_SEL         ("FALSE"),
        .DELAY_SRC            ("IDATAIN"),
        .HIGH_PERFORMANCE_MODE("TRUE"),
        .IDELAY_TYPE          ("VAR_LOAD"),
        .IDELAY_VALUE         ('d2),
        .REFCLK_FREQUENCY     (200.0),
        .SIGNAL_PATTERN       ("CLOCK")
    ) u_delay_fco (
        .IDATAIN   (clk_fco_ibuf),
        .DATAOUT   (clk_fco_delayed),
        .C         (clk_out_200M),
        .CE        (1'b0),
        .INC       (1'b0),
        .LD        (vio_load_vec[9]),
        .REGRST    (1'b0),
        .CNTVALUEIN(vio_tap_fco),
        .DATAIN    (1'b0),
        .LDPIPEEN  (1'b0),
        .CINVCTRL  (1'b0)
    );
    BUFIO u_bufio_dco (
        .I(clk_dco_delayed),
        .O(adc_clk_io)
    );
    BUFR #(
        .BUFR_DIVIDE("BYPASS"),
        .SIM_DEVICE ("7SERIES")
    ) u_bufr_dco (
        .I  (clk_dco_delayed),
        .O  (adc_clk_logic),
        .CE (1'b1),
        .CLR(1'b0)
    );
    assign adc_clk_global = adc_clk_logic;

    vio_delay_ctrl u_vio_delay (
        .probe_in0  (idelay_rdy),
        .clk        (clk_out_200M),
        .probe_out0 (vio_tap_a0),
        .probe_out1 (vio_tap_a1),
        .probe_out2 (vio_tap_b0),
        .probe_out3 (vio_tap_b1),
        .probe_out4 (vio_tap_c0),
        .probe_out5 (vio_tap_c1),
        .probe_out6 (vio_tap_d0),
        .probe_out7 (vio_tap_d1),
        .probe_out8 (vio_tap_dco),
        .probe_out9 (vio_tap_fco),
        .probe_out10(vio_load_vec)
    );
endmodule
