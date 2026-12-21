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

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
