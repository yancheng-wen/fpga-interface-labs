# fpga-jesd204b-lab

## JESD204B 数据接收

我从四通道 500 MSPS 采集卡中保留两组 JESD204B 接收链路，直接在写入 DDR 前观察每个通道的样点顺序。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

我从第 8 页的 AD9680 找到差分输出、SPI、SYSREF 和返回的 SYNC，再沿第 9 页核对时钟分配。两组四条 lane 各有参考时钟。SYSREF 提供对齐参考，SYNC 用于反馈链路同步状态。

接收端复用原工程的 JESD204 PHY 和 JESD204 接收核配置，两组各实例化一次。参考时钟 125 MHz，每拍交付 128 位，合计每组每拍八个样点。生成硬件需有效的 JESD204 IP 授权，本次构建使用硬件评估许可，有运行时限。

先配置 LMK04828，再写两片 ADC。接收端依次经历码组同步、初始通道对齐和数据传输。unpack 只在有效拍更新输出。A 路第一个字由 data[7:0] 和 data[39:32] 拼成，B 路则取 [71:64] 和 [103:96]。每路最早的字放在 [63:48]。 两组 SYNC 从 125 MHz 返回 10 MHz 配置域时，我分别用两级寄存器同步。直接用异步状态判断重启曾出现 −0.148 ns 的建立时间裕量。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/check_status.tcl
vivado -mode batch -source scripts/build.tcl
~~~

我让两个转换通道分别递增和递减，每五拍插入一拍无效数据。64 拍内逐字检查两个 64 位输出，并核对选通。图中取每路首字的低八位，空拍时数据保持。该测试覆盖解包逻辑，串行同步需结合硬件观察。

WNS +3.068 ns · WHS +0.050 ns · LUT / FF / BRAM 7846 / 7260 / 16.5 · DRC RPBF-3, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。

原 500 MSPS 工程的 ILA 同时记录了两组接收实例的四路首样点。我先对照两组 SYNC 和帧错误，再看 valid 是否连续。只有某一路波形跳变时，优先用固定递增码核查字节拼接和 lane 顺序。

ILA probe0 · [291:290] SYNC · [289:258] frame errors · [257:256] valid · [255:0] A / B / C / D

[调试笔记](https://yancheng-wen.github.io/projects/jesd204b-lab.html)

## JESD204B Data Reception

I kept the two receiver links from my four-channel 500 MSPS card and inspected sample order before DDR buffering.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

On sheet 8 I traced the AD9680 lanes, SPI, SYSREF and SYNC return. Sheet 9 shows clock distribution. Each group of four lanes has its own reference. SYSREF provides an alignment reference and SYNC reports link synchronization.

Each link instantiates the original JESD204 PHY and RX IP configurations. A 125 MHz reference supports a 128-bit beat with eight samples per link. Hardware generation requires a valid JESD204 license. This build used a time-limited hardware evaluation license.

I configure the LMK04828 before both ADCs. Code group synchronization and initial lane alignment precede payload transfer. On valid beats, unpack combines data[7:0] with [39:32] for A and [71:64] with [103:96] for B. The earliest word occupies [63:48] of each output. I synchronize each SYNC signal through two stages before the 10 MHz configuration logic checks for a restart. The direct crossing from 125 MHz had −0.148 ns setup slack.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/check_status.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The two test streams count in opposite directions with one invalid beat in five. I check both 64-bit outputs and the strobe for 64 beats. The plot shows the low byte of the first word on each channel. Values hold across gaps. Serial synchronization is a separate hardware check.

WNS +3.068 ns · WHS +0.050 ns · LUT / FF / BRAM 7846 / 7260 / 16.5 · DRC RPBF-3, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board.

The original 500 MSPS ILA capture shows the first sample of all four channels across both links. I compare SYNC and frame errors before checking valid continuity. If just one channel jumps, a ramp pattern helps isolate byte or lane order.

ILA probe0 · [291:290] SYNC · [289:258] frame errors · [257:256] valid · [255:0] A / B / C / D

[Notes](https://yancheng-wen.github.io/en/projects/jesd204b-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. Only configuration files are provided. scripts/create.tcl recreates debug and clock IP and the SGMII core where applicable. JESD204B imports its two receiver XCI files directly. No generated vendor HDL is bundled.
