`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 2026/03/26 17:29:28
// Design Name:
// Module Name: top_all
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module top_all(
	input                             sys_clk_p,                    //system clock positive on board
	input                             sys_clk_n,

  output [14:0]DDR3_0_addr,
  output [2:0]DDR3_0_ba,
  output DDR3_0_cas_n,
  output [0:0]DDR3_0_ck_n,
  output [0:0]DDR3_0_ck_p,
  output [0:0]DDR3_0_cke,
  output [0:0]DDR3_0_cs_n,
  output [3:0]DDR3_0_dm,
  inout [31:0]DDR3_0_dq,
  inout [3:0]DDR3_0_dqs_n,
  inout [3:0]DDR3_0_dqs_p,
  output [0:0]DDR3_0_odt,
  output DDR3_0_ras_n,
  output DDR3_0_reset_n,
  output DDR3_0_we_n

//  output init_calib_complete_0,
//  input [3:0]pcie_mgt_0_rxn,
//  input [3:0]pcie_mgt_0_rxp,
//  output [3:0]pcie_mgt_0_txn,
//  output [3:0]pcie_mgt_0_txp,
//  input [0:0]pcie_ref_clk_clk_n,
//  input [0:0]pcie_ref_clk_clk_p,
//  input pcie_rst_n,
//  output user_lnk_up_0
    );

wire rst;
assign rst = 1'd1;

wire sys_clk;
wire sys_clk_200MHz;

IBUFDS sys_clk_ibufgds
(
.O                              (sys_clk_200MHz           ),
.I                              (sys_clk_p                ),
.IB                             (sys_clk_n                )
);

clk_wiz_0 instance_name
   (
    .clk_out1(sys_clk),
    .locked(),
    .clk_in1(sys_clk_200MHz));

wire [29:0]S0_AXI_araddr;
wire [1:0]S0_AXI_arburst;
wire [3:0]S0_AXI_arcache;
wire [5:0]S0_AXI_arid;
wire [7:0]S0_AXI_arlen;
wire S0_AXI_arlock;
wire [2:0]S0_AXI_arprot;
wire [3:0]S0_AXI_arqos;
wire S0_AXI_arready;
wire [2:0]S0_AXI_arsize;
wire S0_AXI_arvalid;
wire [29:0]S0_AXI_awaddr;
wire [1:0]S0_AXI_awburst;
wire [3:0]S0_AXI_awcache;
wire [5:0]S0_AXI_awid;
wire [7:0]S0_AXI_awlen;
wire S0_AXI_awlock;
wire [2:0]S0_AXI_awprot;
wire [3:0]S0_AXI_awqos;
wire S0_AXI_awready;
wire [2:0]S0_AXI_awsize;
wire S0_AXI_awvalid;
wire [5:0]S0_AXI_bid;
wire S0_AXI_bready;
wire [1:0]S0_AXI_bresp;
wire S0_AXI_bvalid;
wire [127:0]S0_AXI_rdata;
wire [5:0]S0_AXI_rid;
wire S0_AXI_rlast;
wire S0_AXI_rready;
wire [1:0]S0_AXI_rresp;
wire S0_AXI_rvalid;
wire [127:0]S0_AXI_wdata;
wire S0_AXI_wlast;
wire S0_AXI_wready;
wire [15:0]S0_AXI_wstrb;
wire S0_AXI_wvalid;
wire                 UI_CLK;
wire                 rst_n;
wire init_calib_complete_0;
wire [7:0] ddr3_status;

wire [127:0] data_ddr3;
wire [7:0]   rd_size_ddr3;
wire [31:0]  count_ddr3_PC;
wire         rden_ddr3;

reg [127:0] data_ddr3_cnt = 128'd0;
// 同步时钟累加，和DDR工作时钟完全对齐
always @(posedge UI_CLK) begin
    if (rden_ddr3) data_ddr3_cnt <= data_ddr3_cnt + 128'd1;
end

assign data_ddr3 = data_ddr3_cnt;
assign rd_size_ddr3 = 8'd32;
assign count_ddr3_PC = 32'd100;

wire read_ddr;
vio_0 your_instance_name (
  .clk(UI_CLK),                // input wire clk
  .probe_in0(),    // input wire [0 : 0] probe_in0
  .probe_out0(read_ddr)  // output wire [0 : 0] probe_out0
);

axi_ddr u_axi_ddr(
	.ui_clk(UI_CLK) ,
	.rst_n(~rst_n) ,
	.m_axi_awid(S0_AXI_awid) , //写地址ID
	.m_axi_awaddr(S0_AXI_awaddr) , //存储器映射写入地址
	.m_axi_awlen(S0_AXI_awlen) , //主写入地址长度
	.m_axi_awsize(S0_AXI_awsize) , //主写入地址大小
	.m_axi_awburst(S0_AXI_awburst) , //主写入地址突发类型
	.m_axi_awlock(S0_AXI_awlock) , //主写锁定类型
	.m_axi_awcache(S0_AXI_awcache) , //主写总线存储类型
	.m_axi_awprot(S0_AXI_awprot) , //主写信号的访问级别
	.m_axi_awqos(S0_AXI_awqos) , //写端发送标识符
	.m_axi_awvalid(S0_AXI_awvalid) , //写地址有效信号
	.m_axi_awready(S0_AXI_awready) , //主写入地址就绪
	.m_axi_wdata(S0_AXI_wdata) , //主写入数据
	.m_axi_wstrb(S0_AXI_wstrb) , //主写入选通
	.m_axi_wlast(S0_AXI_wlast) , //主写入一次结束
	.m_axi_wvalid(S0_AXI_wvalid) , //主写入数据有效
	.m_axi_wready(S0_AXI_wready) , //主写入就绪
	.m_axi_bid(S0_AXI_bid) , //主响应 ID
	.m_axi_bresp(S0_AXI_bresp) , //主写入响应
	.m_axi_bvalid(S0_AXI_bvalid) , //主写入响应有效
	.m_axi_bready(S0_AXI_bready) , //主响应就绪

	.m_axi_arid(S0_AXI_arid) , //读地址ID
	.m_axi_araddr(S0_AXI_araddr) , //存储器映射读取地址
	.m_axi_arlen(S0_AXI_arlen) , //主读取突发长度
	.m_axi_arsize(S0_AXI_arsize) , //主读取突发大小
	.m_axi_arburst(S0_AXI_arburst) , //主读取突发类型
	.m_axi_arlock(S0_AXI_arlock) , //主读锁定类型
	.m_axi_arcache(S0_AXI_arcache) , //主读总线存储类型
	.m_axi_arprot(S0_AXI_arprot) , //主读信号的访问级别
	.m_axi_arqos(S0_AXI_arqos) , //读端发送标识符
	.m_axi_arvalid(S0_AXI_arvalid) , //读地址有效信号
	.m_axi_arready(S0_AXI_arready) , //主读取地址就绪
	.m_axi_rid(S0_AXI_rid) , //主读取 ID
	.m_axi_rdata(S0_AXI_rdata) , //主读取数据
	.m_axi_rresp(S0_AXI_rresp) , //主读取响应
	.m_axi_rlast(S0_AXI_rlast) , //主读取一次结束
	.m_axi_rvalid(S0_AXI_rvalid) , //主读取数据有效
	.m_axi_rready(S0_AXI_rready) , //主读取数据就绪

	.count_ddr3_PC(count_ddr3_PC),
	.init_calib_complete_0(init_calib_complete_0),
	.data_ddr3(data_ddr3),
	.rd_size_ddr3(rd_size_ddr3),
	.rden_ddr3(rden_ddr3),
	.ddr3_status(ddr3_status),
	.read_ddr(read_ddr)
	);

design_ddr3_pxie_wrapper u_design_ddr3_pxie_wrapper
   (.DDR3_0_addr(DDR3_0_addr),
    .DDR3_0_ba(DDR3_0_ba),
    .DDR3_0_cas_n(DDR3_0_cas_n),
    .DDR3_0_ck_n(DDR3_0_ck_n),
    .DDR3_0_ck_p(DDR3_0_ck_p),
    .DDR3_0_cke(DDR3_0_cke),
    .DDR3_0_cs_n(DDR3_0_cs_n),
    .DDR3_0_dm(DDR3_0_dm),
    .DDR3_0_dq(DDR3_0_dq),
    .DDR3_0_dqs_n(DDR3_0_dqs_n),
    .DDR3_0_dqs_p(DDR3_0_dqs_p),
    .DDR3_0_odt(DDR3_0_odt),
    .DDR3_0_ras_n(DDR3_0_ras_n),
    .DDR3_0_reset_n(DDR3_0_reset_n),
    .DDR3_0_we_n(DDR3_0_we_n),
    .S0_AXI_awaddr(S0_AXI_awaddr),
    .S0_AXI_awburst(S0_AXI_awburst),
    .S0_AXI_awcache(S0_AXI_awcache),
    .S0_AXI_awid(S0_AXI_awid),
    .S0_AXI_awlen(S0_AXI_awlen),
    .S0_AXI_awlock(S0_AXI_awlock),
    .S0_AXI_awprot(S0_AXI_awprot),
    .S0_AXI_awqos(S0_AXI_awqos),
    .S0_AXI_awready(S0_AXI_awready),
    .S0_AXI_awsize(S0_AXI_awsize),
    .S0_AXI_awvalid(S0_AXI_awvalid),
    .S0_AXI_bid(S0_AXI_bid),
    .S0_AXI_bready(S0_AXI_bready),
    .S0_AXI_bresp(S0_AXI_bresp),
    .S0_AXI_bvalid(S0_AXI_bvalid),
    .S0_AXI_wdata(S0_AXI_wdata),
    .S0_AXI_wlast(S0_AXI_wlast),
    .S0_AXI_wready(S0_AXI_wready),
    .S0_AXI_wstrb(S0_AXI_wstrb),
    .S0_AXI_wvalid(S0_AXI_wvalid),

    .S0_AXI_rdata(S0_AXI_rdata),
    .S0_AXI_rid(S0_AXI_rid),
    .S0_AXI_rlast(S0_AXI_rlast),
    .S0_AXI_rready(S0_AXI_rready),
    .S0_AXI_rresp(S0_AXI_rresp),
    .S0_AXI_rvalid(S0_AXI_rvalid),
    .S0_AXI_araddr(S0_AXI_araddr),
    .S0_AXI_arburst(S0_AXI_arburst),
    .S0_AXI_arcache(S0_AXI_arcache),
    .S0_AXI_arid(S0_AXI_arid),
    .S0_AXI_arlen(S0_AXI_arlen),
    .S0_AXI_arlock(S0_AXI_arlock),
    .S0_AXI_arprot(S0_AXI_arprot),
    .S0_AXI_arqos(S0_AXI_arqos),
    .S0_AXI_arready(S0_AXI_arready),
    .S0_AXI_arsize(S0_AXI_arsize),
    .S0_AXI_arvalid(S0_AXI_arvalid),

    .aclk(UI_CLK),
    .ui_clk_sync_rst_0(rst_n),
    .init_calib_complete_0(init_calib_complete_0),

    .sys_clk(sys_clk),
    .sys_rst_0(rst)
);

ila_0 u_ila (
    .clk(UI_CLK),
    .probe0(rst_n),
    .probe1(S0_AXI_arvalid),
    .probe2(S0_AXI_arready),
    .probe3(S0_AXI_rvalid),
    .probe4(S0_AXI_rready),
    .probe5(read_ddr),
    .probe6(S0_AXI_rlast),
    .probe7(rden_ddr3),
    .probe8(S0_AXI_bresp),
    .probe9(ddr3_status),
    .probe10(S0_AXI_araddr),
    .probe11(S0_AXI_rdata),
    .probe12(S0_AXI_awaddr),
    .probe13(S0_AXI_wdata)
);

endmodule
