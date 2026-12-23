# PCIe XDMA 数据传输 / PCIe XDMA Data Transfers

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/xdma-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/xdma-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +0.765 ns · WHS +0.036 ns · LUT / FF / BRAM 16717 / 19284 / 32.5 · DRC CHECK-3, REQP-1839, REQP-1840, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

## PCIe XDMA 数据传输

调试 PCIe 采集卡时，系统能枚举设备只是第一步。我沿着链路状态、DMA 传输和 AXI4 响应，记录怎样定位主机写入与读回不一致的问题。

先核对主机协商出的链路速率和宽度，再看 H2C 写握手和 C2H 读握手。用片上 RAM 替代采集缓存后，回读结果不受 ADC 和 DDR3 的影响。

**上板条件**  需要 Gen2 ×4 插槽、100 MHz 参考和 Linux XDMA 驱动。确认 xdma0 指向这块测试板后，运行 python3 host.py --write-lab-window，覆盖并校验片上 RAM 的前 256 字节。

### 先检查链路，再核对 256 字节

我把链路状态放在 probe0[31]，用 [27:26] 同时为 1 捕获写握手，用 [18:17] 同时为 1 捕获读握手。主机端先核对 PCIe 速率、通道数和 Linux XDMA 驱动设备号。仅在确认 xdma0 是本例设备后运行 python3 host.py --write-lab-window。它会覆盖起始 256 字节，随后读回逐字节比较。

## PCIe XDMA Data Transfers

PCIe enumeration is the first check on an acquisition card. I follow link status, DMA transfers and AXI4 responses to locate differences between host writes and reads.

Check negotiated speed and width before H2C writes and C2H reads. On-chip RAM isolates this comparison from ADC and DDR3 behavior.

**Hardware**  Use a Gen2 x4 slot, a 100 MHz reference and the Linux XDMA driver. Confirm xdma0 is this board before running python3 host.py --write-lab-window. It overwrites and checks the first 256 bytes of test RAM.

### Check the link, then verify 256 bytes

I mapped link-up to probe0[31]. Trigger on [27:26] = 11 for writes and [18:17] = 11 for reads. Verify the PCIe speed, lane count and Linux XDMA device number. Only when xdma0 is the test endpoint, run python3 host.py --write-lab-window. It overwrites the first 256 bytes and compares the readback byte by byte.

## 从主机枚举到 DMA 回读

1. 上电前确认插槽、参考时钟和复位。先用 lspci -nn 查看设备，再用 lspci -vv -s BDF 比较 LnkCap 和 LnkSta。配置为 Gen2 ×4 时，目标是 5 GT/s、Width x4。链路降宽时先查插槽布线和通道顺序。

2. 核实设备号后检查 /dev/xdma0_h2c_0 与 /dev/xdma0_c2h_0。用 host.py写入 00 到 FF。128 位总线每拍 16 字节，256 字节共 16 个有效数据拍。DMA 可以拆分事务，要按握手累计，不能只数时钟周期。

3. 若主机报错，先看 [31:30] 的链路和复位，再看 B 通道 [22:21] 与 R 通道 [15:14] 的响应。此窗口只接受 4 KiB 内对齐、全宽的 INCR 请求。通过一次读回只能证明这段路径的数据一致性。

## From enumeration to DMA readback

1. Check the slot, reference clock and reset. Locate the endpoint with lspci -nn and compare LnkCap and LnkSta using lspci -vv -s BDF. The target is 5 GT/s at x4. Inspect slot wiring and lane order if fewer lanes negotiate.

2. Verify the device identity and both /dev/xdma0_h2c_0 and /dev/xdma0_c2h_0. The host script writes 00 through FF. At 16 bytes per 128-bit transfer, expect 16 accepted beats in total. DMA can split transactions, so count handshakes across bursts.

3. Check link and reset on bits 31 and 30, then BRESP on bits 22 and 21 and RRESP on bits 15 and 14. This 4 KiB window accepts aligned, full-width INCR bursts. The readback checks data integrity over that range only.

## 工程文件 / Source map

- RTL — top.v · window_ram.v
- IP — dma.xci · monitor.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.


### [Kintex-7 · XDMA 直连 DDR3 / Kintex-7 · XDMA to DDR3](./k7-ddr/)

在片上 RAM 上核对完读写方向后，我把目标换成外部 DDR3。沿图从 XDMA 的 M_AXI 跟到 SmartConnect，再到 MIG 的 S_AXI。Gen2 ×4 链路把主机请求送入 128 位 AXI 数据通路，DDR3 在设备地址空间的 0x00000000 起映射 1 GiB。


### [双通路 · 数据搬运与寄存器控制 / Separate DMA and register paths](./k7-dual/)

这套设计保留了自定义 IP axi_ddr_dbg。XDMA 和板内主机都可以访问从零开始的 1 GiB DDR3，另一条 M_AXI_LITE 经 AXI BRAM Controller 访问 0xC0000000 开始的 8 KiB 控制窗口。两条地址空间的偏移要分别计算。


### [Artix-7 · 移植时重新核对基址 / Artix-7 · Check the base address](./a7-ddr/)

这张图使用 XC7A100T。与 K7 版本相比，最容易忽略的区别是 DDR3 地址段从 0x80000000 开始。复制主机程序时，先在 Address Editor 确认目标窗口，再检查参考时钟、PCIe 复位极性与 MIG 器件配置。
