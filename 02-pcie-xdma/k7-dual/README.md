# 双通路 · 数据搬运与寄存器控制 · Separate DMA and register paths

这套设计保留了自定义 IP axi_ddr_dbg。XDMA 和板内主机都可以访问从零开始的 1 GiB DDR3，另一条 M_AXI_LITE 经 AXI BRAM Controller 访问 0xC0000000 开始的 8 KiB 控制窗口。两条地址空间的偏移要分别计算。

The custom axi_ddr_dbg master and XDMA share 1 GiB of DDR3 at offset zero. M_AXI_LITE reaches an independent 8 KiB control window at 0xC0000000 through the AXI BRAM Controller. Calculate offsets separately for each space.

先用 0x4C 检查固定返回值。控制偏移 0x38 的 bit 0 驱动低有效 DDR3 复位。phase_top 把 rd_size_ddr 固定为 1，而 axi_ddr_dbg 要求至少 16，因此这个历史版本的板内主机保持等待。验证板内写入应改接真实 FIFO 并保证连续供数。IP 元数据已关联 ui_clk 和 m_axi，仍需核对异步复位释放与互连 ID 位宽告警。

Check the fixed response at 0x4C first. Bit 0 at offset 0x38 drives active-low DDR3 reset. The phase_top fixture reports one word while axi_ddr_dbg requires at least 16. The local writer therefore waits in this historical design. Connect a real FIFO with sustained data before testing local writes. The IP now associates ui_clk with m_axi. Review asynchronous reset release and interconnect ID width warnings.

## Vivado 2019.2 · xc7k325tffg900 / top

来源 / Source · pcie_study_k7.zip

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



Historical routed WNS / WHS (ns) · .182 / .041 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
