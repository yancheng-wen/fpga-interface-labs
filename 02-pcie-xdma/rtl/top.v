module top (
    input        ref_p,
    input        ref_n,
    input        pcie_rst_n,
    input  [3:0] rxp,
    input  [3:0] rxn,
    output [3:0] txp,
    output [3:0] txn
);
    wire sys, clk, rstn, up;
    IBUFDS_GTE2 refbuf (
        .I  (ref_p),
        .IB (ref_n),
        .CEB(1'b0),
        .O  (sys)
    );
    wire [3:0] awid;
    wire [63:0] awaddr;
    wire [7:0] awlen;
    wire [2:0] awsize;
    wire [1:0] awburst;
    wire awvalid;
    wire awready;
    wire [127:0] wdata;
    wire [15:0] wstrb;
    wire wvalid;
    wire wlast;
    wire wready;
    wire [3:0] bid;
    wire [1:0] bresp;
    wire bvalid;
    wire bready;
    wire [3:0] arid;
    wire [63:0] araddr;
    wire [7:0] arlen;
    wire [2:0] arsize;
    wire [1:0] arburst;
    wire arvalid;
    wire arready;
    wire [127:0] rdata;
    wire rvalid;
    wire rlast;
    wire [3:0] rid;
    wire [1:0] rresp;
    wire rready;
    dma endpoint (
        .sys_clk                      (sys),
        .sys_rst_n                    (pcie_rst_n),
        .pci_exp_rxp                  (rxp),
        .pci_exp_rxn                  (rxn),
        .pci_exp_txp                  (txp),
        .pci_exp_txn                  (txn),
        .axi_aclk                     (clk),
        .axi_aresetn                  (rstn),
        .user_lnk_up                  (up),
        .usr_irq_req                  (1'b0),
        .cfg_mgmt_addr                (19'b0),
        .cfg_mgmt_write               (1'b0),
        .cfg_mgmt_write_data          (32'b0),
        .cfg_mgmt_byte_enable         (4'b0),
        .cfg_mgmt_read                (1'b0),
        .cfg_mgmt_type1_cfg_reg_access(1'b0),
        .m_axi_awid                   (awid),
        .m_axi_awaddr                 (awaddr),
        .m_axi_awlen                  (awlen),
        .m_axi_awsize                 (awsize),
        .m_axi_awburst                (awburst),
        .m_axi_awvalid                (awvalid),
        .m_axi_awready                (awready),
        .m_axi_wdata                  (wdata),
        .m_axi_wstrb                  (wstrb),
        .m_axi_wvalid                 (wvalid),
        .m_axi_wlast                  (wlast),
        .m_axi_wready                 (wready),
        .m_axi_bid                    (bid),
        .m_axi_bresp                  (bresp),
        .m_axi_bvalid                 (bvalid),
        .m_axi_bready                 (bready),
        .m_axi_arid                   (arid),
        .m_axi_araddr                 (araddr),
        .m_axi_arlen                  (arlen),
        .m_axi_arsize                 (arsize),
        .m_axi_arburst                (arburst),
        .m_axi_arvalid                (arvalid),
        .m_axi_arready                (arready),
        .m_axi_rdata                  (rdata),
        .m_axi_rvalid                 (rvalid),
        .m_axi_rlast                  (rlast),
        .m_axi_rid                    (rid),
        .m_axi_rresp                  (rresp),
        .m_axi_rready                 (rready)
    );
    window_ram ram (
        clk,
        rstn,
        awid,
        awaddr,
        awlen,
        awsize,
        awburst,
        awvalid,
        awready,
        wdata,
        wstrb,
        wvalid,
        wlast,
        wready,
        bid,
        bresp,
        bvalid,
        bready,
        arid,
        araddr,
        arlen,
        arsize,
        arburst,
        arvalid,
        arready,
        rdata,
        rvalid,
        rlast,
        rid,
        rresp,
        rready
    );
    monitor ila (
        .clk(clk),
        .probe0({
            up,
            rstn,
            awvalid,
            awready,
            wvalid,
            wready,
            wlast,
            bvalid,
            bready,
            bresp,
            arvalid,
            arready,
            rvalid,
            rready,
            rlast,
            rresp,
            awaddr[10:4],
            araddr[10:4]
        })
    );
endmodule
