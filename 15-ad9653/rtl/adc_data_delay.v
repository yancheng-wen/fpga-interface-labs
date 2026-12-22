module adc_data_delay #(
    parameter integer IDELAY_VALUE = 0
) (
    input  wire       clk_200m,
    input  wire       data_in,
    output wire       data_out,
    input  wire [4:0] i_tap_value,
    input  wire       i_tap_load
);
    IDELAYE2 #(
        .CINVCTRL_SEL         ("FALSE"),
        .DELAY_SRC            ("IDATAIN"),
        .HIGH_PERFORMANCE_MODE("TRUE"),
        .IDELAY_TYPE          ("VAR_LOAD"),
        .IDELAY_VALUE         (IDELAY_VALUE),
        .PIPE_SEL             ("FALSE"),
        .REFCLK_FREQUENCY     (200.0),
        .SIGNAL_PATTERN       ("DATA")
    ) idelay_inst (
        .CNTVALUEOUT(),
        .DATAOUT    (data_out),
        .C          (clk_200m),
        .CE         (1'b0),
        .CINVCTRL   (1'b0),
        .CNTVALUEIN (i_tap_value),
        .DATAIN     (1'b0),
        .IDATAIN    (data_in),
        .INC        (1'b0),
        .LD         (i_tap_load),
        .LDPIPEEN   (1'b0),
        .REGRST     (1'b0)
    );
endmodule
