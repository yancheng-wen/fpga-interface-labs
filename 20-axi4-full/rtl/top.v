module top (
    input         sys_100m,
    inout  [63:0] ddr3_dq,
    inout  [ 7:0] ddr3_dqs_p,
    inout  [ 7:0] ddr3_dqs_n,
    output [14:0] ddr3_addr,
    output [ 2:0] ddr3_ba,
    output [ 7:0] ddr3_dm,
    output        ddr3_ck_p,
    output        ddr3_ck_n,
    output        ddr3_cke,
    output        ddr3_cs_n,
    output        ddr3_odt,
    output        ddr3_reset_n,
    output        ddr3_we_n,
    output        ddr3_cas_n,
    output        ddr3_ras_n
);
    wire slow, reset_clk, fb, raw, c200, locked, clk, rst, cal;
    PLLE2_BASE #(
        .CLKIN1_PERIOD (10.0),
        .CLKFBOUT_MULT (10),
        .CLKOUT0_DIVIDE(5),
        .CLKOUT1_DIVIDE(40)
    ) pll (
        .CLKIN1  (sys_100m),
        .CLKFBIN (fb),
        .CLKFBOUT(fb),
        .CLKOUT0 (raw),
        .CLKOUT1 (slow),
        .LOCKED  (locked),
        .RST     (1'b0),
        .PWRDWN  (1'b0)
    );
    BUFG buf200 (
        .I(raw),
        .O(c200)
    );
    BUFG reset_buf (
        .I(slow),
        .O(reset_clk)
    );
    (* ASYNC_REG = "TRUE" *) reg [7:0] release_reset = 0;

    always @(posedge reset_clk or negedge locked)
        if (!locked) release_reset <= 0;
        else release_reset <= {release_reset[6:0], 1'b1};
    reg [1:0] run = 0;

    always @(posedge clk) run <= rst ? 2'b0 : {run[0], 1'b1};
    wire av, wv, wl, ar, wr, bv, bready, rv, rr, dv, last, ready;
    wire [511:0] wd, rd;
    wire [1:0] br, resp;
    wire [ 2:0] state;
    wire [ 3:0] beat;
    wire [ 7:0] passes;
    wire [30:0] addr;
    wire [ 7:0] len;
    axi_test test (
        clk,
        !run[1],
        cal,
        av,
        wv,
        wd,
        wl,
        ar,
        wr,
        bv,
        br,
        bready,
        rv,
        rr,
        dv,
        rd,
        last,
        resp,
        ready,
        state,
        beat,
        passes,
        addr,
        len
    );
    monitor debug (
        .clk(clk),
        .probe0({
            cal,
            state,
            beat,
            passes,
            av,
            ar,
            wv,
            wr,
            wl,
            bv,
            bready,
            br,
            rv,
            rr,
            dv,
            ready,
            last,
            resp
        })
    );
    system_top_mig_7series_0_0 mem (
        .ddr3_addr          (ddr3_addr),
        .ddr3_ba            (ddr3_ba),
        .ddr3_cas_n         (ddr3_cas_n),
        .ddr3_ck_n          (ddr3_ck_n),
        .ddr3_ck_p          (ddr3_ck_p),
        .ddr3_cke           (ddr3_cke),
        .ddr3_ras_n         (ddr3_ras_n),
        .ddr3_reset_n       (ddr3_reset_n),
        .ddr3_we_n          (ddr3_we_n),
        .ddr3_dq            (ddr3_dq),
        .ddr3_dqs_n         (ddr3_dqs_n),
        .ddr3_dqs_p         (ddr3_dqs_p),
        .ddr3_cs_n          (ddr3_cs_n),
        .ddr3_dm            (ddr3_dm),
        .ddr3_odt           (ddr3_odt),
        .sys_clk_i          (c200),
        .clk_ref_i          (c200),
        .sys_rst            (release_reset[7]),
        .ui_clk             (clk),
        .ui_clk_sync_rst    (rst),
        .aresetn            (run[1]),
        .init_calib_complete(cal),
        .app_sr_req         (1'b0),
        .app_ref_req        (1'b0),
        .app_zq_req         (1'b0),
        .s_axi_awid         (4'b0),
        .s_axi_awaddr       (addr),
        .s_axi_awlen        (len),
        .s_axi_awsize       (3'd6),
        .s_axi_awburst      (2'b01),
        .s_axi_awlock       (1'b0),
        .s_axi_awcache      (4'b0),
        .s_axi_awprot       (3'b0),
        .s_axi_awqos        (4'b0),
        .s_axi_awvalid      (av),
        .s_axi_awready      (ar),
        .s_axi_arid         (4'b0),
        .s_axi_araddr       (addr),
        .s_axi_arlen        (len),
        .s_axi_arsize       (3'd6),
        .s_axi_arburst      (2'b01),
        .s_axi_arlock       (1'b0),
        .s_axi_arcache      (4'b0),
        .s_axi_arprot       (3'b0),
        .s_axi_arqos        (4'b0),
        .s_axi_arvalid      (rv),
        .s_axi_arready      (rr),
        .s_axi_wdata        (wd),
        .s_axi_wstrb        ({64{1'b1}}),
        .s_axi_wvalid       (wv),
        .s_axi_wready       (wr),
        .s_axi_wlast        (wl),
        .s_axi_bvalid       (bv),
        .s_axi_bready       (bready),
        .s_axi_bresp        (br),
        .s_axi_rvalid       (dv),
        .s_axi_rready       (ready),
        .s_axi_rdata        (rd),
        .s_axi_rlast        (last),
        .s_axi_rresp        (resp)
    );
endmodule
