module top (
    input         sys_clk,
    input         pxi_fpga_start,
    output        lmk_reset,
    output        lmk_sync,
    output        lmk_sclk,
    output        lmk_csn,
    inout         lmk_sdio,
    output        DAC_SLEEP,
    output [13:0] da1_data
);
    wire sys_rst_n = 1;
    wire clk10, clk200, locked, wr_over, sd, oe;
    clocks mmcm (
        .clk_in1 (sys_clk),
        .reset   (!sys_rst_n),
        .locked  (locked),
        .clk_out1(clk10),
        .clk_out2(clk200)
    );
    reg [15:0] wait_lock = 0;
    always @(posedge clk10) begin
        if (!locked) wait_lock <= 0;
        else if (!wait_lock[15]) wait_lock <= wait_lock + 1;
    end
    assign lmk_sdio = oe ? sd : 1'bz;
    lmk04828_ctrl setup_lmk (
        .sys_clk       (clk10),
        .sys_rst       (!wait_lock[8] && wait_lock < 256),
        .lmk_config_en (wait_lock[15]),
        .wr_over       (wr_over),
        .lmk_status_ld (1'b1),
        .lmk_reset     (lmk_reset),
        .lmk_sync      (lmk_sync),
        .lmk_sclk      (lmk_sclk),
        .lmk_csn       (lmk_csn),
        .lmk_sdo       (sd),
        .lmk_sdo_en    (oe),
        .lmk_sdi       (lmk_sdio),
        .pxi_fpga_start(pxi_fpga_start)
    );
    wire arm;
    (* ASYNC_REG="TRUE" *) reg [2:0] configured = 0;
    always @(posedge sys_clk) configured <= {configured[1:0], wr_over};
    control vio (
        .clk       (sys_clk),
        .probe_out0(arm)
    );
    assign DAC_SLEEP = !(configured[2] && arm);
    triangle_wave gen (
        sys_clk,
        !DAC_SLEEP,
        da1_data
    );
    monitor ila (
        .clk   (sys_clk),
        .probe0({arm, DAC_SLEEP, da1_data})
    );
endmodule
