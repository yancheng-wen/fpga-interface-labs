module top (
    input               sys_clk,
    input               sys_rst_n,
    output              lmk_reset,
    output              lmk_sync,
    output              lmk_sclk,
    output              lmk_csn,
    inout               lmk_sdio,
    output wire         ad9680_pwdn,
    output wire         ad9680_sclk,
    output wire         ad9680_csn,
    inout  tri          ad9680_sdio,
    output wire         ad9680_pwdn_2,
    output wire         ad9680_csn_2,
    inout  tri          ad9680_sdio_2,
    output wire         ad9680_sclk_2,
    input  wire         ad9680_sysref_p,
    input  wire         ad9680_sysref_n,
    output wire         ad9680_sync_p,
    output wire         ad9680_sync_n,
    output wire         ad9680_sync_p_2,
    output wire         ad9680_sync_n_2,
    input  wire         ad9680_glblclk_p,
    input  wire         ad9680_glblclk_n,
    input  wire         ad9680_refclk_p,
    input  wire         ad9680_refclk_n,
    input  wire         ad9680_refclk_p_2,
    input  wire         ad9680_refclk_n_2,
    input  wire [07:00] ad9680_rxp,
    input  wire [07:00] ad9680_rxn,
    input  wire         pxi_fpga_start
);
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
    wire raw, coreclk, sysref, s0, s1, reset_gt, valid0, valid1;
    wire [15:0] err0, err1;
    wire [63:0] a, b, c, d;
    IBUFDS global_input (
        .I (ad9680_glblclk_p),
        .IB(ad9680_glblclk_n),
        .O (raw)
    );
    BUFG global_buffer (
        .I(raw),
        .O(coreclk)
    );
    IBUFDS sysref_input (
        .I (ad9680_sysref_p),
        .IB(ad9680_sysref_n),
        .O (sysref)
    );
    assign ad9680_sync_p   = s0;
    assign ad9680_sync_n   = ~s0;
    assign ad9680_sync_p_2 = s1;
    assign ad9680_sync_n_2 = ~s1;
    wire [1:0] status10;
    link_status status_cdc (
        clk10,
        {s1, s0},
        status10
    );
    AD9680_Config configure (
        clk10,
        wait_lock < 256,
        wr_over
        ,,
        status10[0],
        status10[1],
        ad9680_pwdn,
        ad9680_sclk,
        ad9680_csn,
        ad9680_sdio,
        ad9680_pwdn_2,
        ad9680_sclk_2,
        ad9680_csn_2,
        ad9680_sdio_2,
        reset_gt
    );
    receiver first (
        sys_clk,
        locked,
        ad9680_refclk_p,
        ad9680_refclk_n,
        coreclk,
        sysref,
        reset_gt,
        ad9680_rxp[3:0],
        ad9680_rxn[3:0],
        s0,
        err0,
        valid0,
        a,
        b
    );
    receiver second (
        sys_clk,
        locked,
        ad9680_refclk_p_2,
        ad9680_refclk_n_2,
        coreclk,
        sysref,
        reset_gt,
        ad9680_rxp[7:4],
        ad9680_rxn[7:4],
        s1,
        err1,
        valid1,
        c,
        d
    );
    monitor ila (
        .clk   (coreclk),
        .probe0({s0, s1, err0, err1, valid0, valid1, a, b, c, d})
    );
endmodule
