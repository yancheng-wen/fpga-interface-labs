# Kintex-7 · XDMA 直连 DDR3 · Kintex-7 · XDMA to DDR3

在片上 RAM 上核对完读写方向后，我把目标换成外部 DDR3。沿图从 XDMA 的 M_AXI 跟到 SmartConnect，再到 MIG 的 S_AXI。Gen2 ×4 链路把主机请求送入 128 位 AXI 数据通路，DDR3 在设备地址空间的 0x00000000 起映射 1 GiB。

After testing direction with on-chip RAM, I move the traffic to DDR3. Follow M_AXI from the Gen2 ×4 XDMA core through SmartConnect to S_AXI on the MIG. The 128-bit path addresses a 1 GiB region starting at device offset 0x00000000.

我先确认 PCIe 枚举和链路宽度，再确认 MIG 校准完成。选一段空闲地址，写入 16 拍、每拍 16 字节的递增码，再从同址读回 256 字节。只在确认板上没有其他写入者后做这个测试。若首包正确而第二包重复，先对照两次起始地址和实际搬运长度。

I check enumeration, negotiated width and MIG calibration separately. With other writers stopped, I use a scratch region for 16 beats of 16 bytes, then read back 256 bytes from the same address. If the second block repeats, I compare the two starting offsets and actual transfer lengths.

## Vivado 2019.2 · xc7k325tffg900 / design_ddr3_pxie_wrapper

来源 / Source · test111/pcie_study_k7

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



Historical routed WNS / WHS (ns) · .182 / .037 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
