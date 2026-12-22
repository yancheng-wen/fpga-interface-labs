module top (
    input  clk_100m,
    input  adc_dout,
    output adc_cs,
    output adc_sclk,
    output adc_din
);
    wire clk, locked;
    clocks mmcm (
        .clk_in1 (clk_100m),
        .reset   (1'b0),
        .clk_out1(clk),
        .locked  (locked)
    );
    reg [7:0] release_pipe = 0;
    always @(posedge clk) release_pipe <= {release_pipe[6:0], locked};
    wire [23:0] data;
    wire [3:0] channel, state;
    wire valid, error, configured, id_ok;
    ad7172_top #(
        .CLK_FREQ (50000000),
        .SCLK_FREQ(1000000)
    ) adc (
        .clk           (clk),
        .rst_n         (release_pipe[7]),
        .adc_cs        (adc_cs),
        .adc_sclk      (adc_sclk),
        .adc_din       (adc_din),
        .adc_dout      (adc_dout),
        .adc_data      (data),
        .adc_channel   (channel),
        .adc_data_valid(valid),
        .adc_error     (error),
        .adc_configured(configured),
        .adc_id_ok     (id_ok),
        .debug_state   (state)
    );
    monitor ila (
        .clk(clk),
        .probe0({
            adc_cs,
            adc_sclk,
            adc_din,
            adc_dout,
            configured,
            id_ok,
            valid,
            error,
            state,
            channel,
            data
        })
    );
endmodule
