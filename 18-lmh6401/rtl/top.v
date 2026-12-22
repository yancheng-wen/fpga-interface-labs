module top (
    input  sys_clk,
    output AFE_SPI_CLK,
    output AFE_SPI_SDI,
    output AFE0_SPI_CS_N,
    output AFE1_SPI_CS_N,
    output AFE2_SPI_CS_N,
    output AFE3_SPI_CS_N
);
    wire [8:0] command;
    wire [3:0] selects;
    wire [15:0] word;
    wire busy;
    assign {AFE3_SPI_CS_N, AFE2_SPI_CS_N, AFE1_SPI_CS_N, AFE0_SPI_CS_N} = selects;
    control vio (
        .clk       (sys_clk),
        .probe_out0(command)
    );
    gain_spi driver (
        sys_clk,
        command[8],
        command[7:6],
        command[5:0],
        selects,
        AFE_SPI_CLK,
        AFE_SPI_SDI,
        busy,
        word
    );
    monitor ila (
        .clk   (sys_clk),
        .probe0({command, busy, selects, AFE_SPI_CLK, AFE_SPI_SDI, word})
    );
endmodule
