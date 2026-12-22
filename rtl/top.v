module top (
    input            clk_100M,
    input            AD_SDO,
    input            AD_DCLK,
    input            AD_FSYNC,
    input      [7:0] AD_DOUT,
    output           AD_GPIO0,
    output           AD_GPIO1,
    output           AD_MODE,
    output           AD_SCLK,
    output           AD_SDI,
    output           AD_CS,
    output           AD_RESETN,
    output reg       AD_START = 0
);
    reg [17:0] ticks = 0;
    always @(posedge clk_100M) if (ticks < 160000) ticks <= ticks + 1;
    assign AD_RESETN = ticks >= 10000;
    assign AD_MODE   = 1;
    wire done;
    wire [15:0] read_data;
    ads127l18_spi spi (
        clk_100M,
        ticks >= 100000,
        ticks >= 150000 && ticks < 150500,
        1'b0,
        7'b0,
        read_data,
        done,
        AD_GPIO1,
        AD_CS,
        AD_SCLK,
        AD_SDI,
        AD_SDO
    );
    always @(posedge clk_100M) if (done) AD_START <= 1;
    assign AD_GPIO0 = AD_START;
    wire [255:0] frame;
    wire valid;
    frame_rx capture (
        AD_DCLK,
        AD_FSYNC,
        AD_DOUT,
        frame,
        valid
    );
    monitor ila (
        .clk   (AD_DCLK),
        .probe0({AD_FSYNC, valid, frame})
    );
endmodule
