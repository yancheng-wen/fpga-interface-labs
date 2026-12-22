# 17-ad9625

## AD9625 JESD204B 链路同步与数据解包

我从两组接收链路的同步信号入手，检查物理通道顺序、字节对齐和每拍 16 个采样值的拼接。

### 硬件

xc7vx690tffg1157-2 · constraints/top.xdc

对照前两页核对两组 RX、参考时钟和同步回线。板上 SYSREF 正端接到了 FPGA 的负端，差分输入缓冲后做一次反相。两组 SYNC 分别从 E26/D26、H32/G32 输出同一个同步请求。

分别导入 ad9625_phy 与 ad9625_phy_b，保留各自收发器位置。系统参考 200 MHz，字时钟和两路 GT 参考均为 156.25 MHz。移植前核对收发器位置、参考时钟可达性和 IP 许可。

两片 ADC 配置完成后才启动接收。CGS 后从 ILAS 学习逻辑通道号和扰码模式。对每组同位置字节，把 lane0 与 lane1 高四位拼成第一个样点，lane1 低四位与 lane2 拼成第二个，另三条线同理。每拍重复四组。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真向接收逻辑注入字节错位与跨字偏斜，检查 SYNC 释放、ILAS 通道映射、无扰码数据和错误标志。波形从码组同步进入连续有效数据，覆盖数字链路层。

WNS +0.391 ns · WHS +0.056 ns · LUT / FF / BRAM 12038 / 13504 / 72 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

图中是原万兆采集卡 A 链路的 Vivado ILA，2048 为触发位置。先核对就绪、有效和错误三行，再看并行样点。独立工程另保留两组逐样点探针，可区分链路失锁和样点次序问题。

ILA probe0 · [388:384] link A/B · valid A/B · SYNC · [383:192] A · [191:0] B

[调试笔记](https://yancheng-wen.github.io/projects/ad9625-lab.html)

## AD9625 JESD204B Synchronization and Unpacking

I follow synchronization across two receivers, check lane order and alignment, then reconstruct sixteen samples per beat.

### Hardware

xc7vx690tffg1157-2 · constraints/top.xdc

Trace both RX groups, references and sync returns on sheets 1 and 2. The board routes SYSREF positive to the FPGA negative pad, so the receiver inverts it after buffering. E26/D26 and H32/G32 carry the common sync request.

Separate ad9625_phy and ad9625_phy_b configurations preserve transceiver placement. The system reference is 200 MHz. Word and GT reference clocks are 156.25 MHz. Verify GT sites, clock routing and licensing before porting.

Both ADCs initialize before reception. After CGS the receiver learns lane IDs and scrambling from ILAS. For each octet position lane 0 and the upper nibble of lane 1 form sample one. The lower nibble and lane 2 form sample two. Repeat for lanes 3–5 and all four positions.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The digital receiver test injects byte offsets and word skew. It checks SYNC release, learned lane IDs, unscrambled payload and error flags as the link enters DATA.

WNS +0.391 ns · WHS +0.056 ns · LUT / FF / BRAM 12038 / 13504 / 72 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

This is link A in the original optical card capture, triggered at 2048. Read link status, valid and error before examining samples. Separate per-link probes help distinguish loss of lock from ordering errors.

ILA probe0 · [388:384] link A/B · valid A/B · SYNC · [383:192] A · [191:0] B

[Notes](https://yancheng-wen.github.io/en/projects/ad9625-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
