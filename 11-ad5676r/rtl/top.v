module top (
    input  clk_100M,
    output reset,
    output rstsel,
    output gain,
    output spi_sync,
    output spi_sclk,
    output spi_mosi
);
    wire arm;
    wire [23:0] word;
    assign rstsel = 0;
    assign gain   = 1;
    assign reset  = arm;
    control vio (
        .clk       (clk_100M),
        .probe_out0(arm)
    );
    dac_writer writer (
        clk_100M,
        arm,
        spi_sync,
        spi_sclk,
        spi_mosi,
        word
    );
    monitor ila (
        .clk   (clk_100M),
        .probe0({arm, spi_sync, spi_sclk, spi_mosi, word})
    );
endmodule
