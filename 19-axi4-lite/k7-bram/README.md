# AXI-Lite · 从地址窗口到寄存器 · AXI-Lite · From window to registers

主机请求经过 XDMA 的 M_AXI_LITE 和 AXI BRAM Controller，转换成 bram_en、bram_we、地址与数据。控制窗口基址为 0xC0000000，大小 8 KiB。若驱动提供相对窗口的访问接口，传寄存器偏移即可。

XDMA M_AXI_LITE feeds an AXI BRAM Controller that produces bram_en, bram_we, address and data. The 8 KiB window begins at 0xC0000000. Use only the register offset when the driver already addresses that window.

例如偏移 0x08 仅在 bram_en 有效且 bram_we 为 0xF 时更新 Nf0_R 的低 10 位。读偏移 0x4C 选择 fifo_real_dout，本例顶层给出 0xA5A5A5A5。这个固定值能检查地址译码和回读路径，不能证明 DMA 已经传输采样数据。

At offset 0x08, Nf0_R takes the low ten data bits only with bram_en and byte mask 0xF. A read at 0x4C selects fifo_real_dout, tied to 0xA5A5A5A5 here. That checks decoding and readback independently of sample DMA.

## Vivado 2019.2 · xc7k325tffg900 / top

来源 / Source · pcie_study_k7_bram

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



Historical routed WNS / WHS (ns) · .892 / .033 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
