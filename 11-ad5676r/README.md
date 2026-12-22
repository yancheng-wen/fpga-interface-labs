# fpga-ad5676r-lab

## AD5676R 多通道输出

调试 PXIe 模拟量输出板时，我用各不相同的目标码检查通道地址，再用示波器核对每个端子的输出。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

先看第 4 页的 SYNC、SCLK、DIN，再看 GAIN、RSTSEL 和复位。GAIN 决定增益选择，RSTSEL 决定复位码。DAC 引脚到板卡端子之间还有模拟调理，必须分别核对两个测点。

我把 100 MHz 时钟每十拍翻转一次得到 5 MHz 串行时钟。VIO 的 probe_out0 默认 0，器件保持复位。先断开外部负载并确认量程，再置 1。关闭时回到复位状态。

dac_writer 拉低 SYNC 后从高位发出 24 位命令。命令 3 表示写入并更新目标通道，地址从 0 轮询到 7，数据从 0x0100 增至 0x0800。每个下降沿采样，最后一个下降沿过后才释放片选。两帧之间空闲 1 ms。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真缩短帧间空闲时间，保持每位 20 拍。接收模型在下降沿重组八帧，与 0x300100 到 0x370800 的预期值逐帧比较，并验证关闭后的空闲电平。图中显示首帧。

WNS +5.977 ns · WHS +0.066 ns · LUT / FF / BRAM 1221 / 2150 / 2 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。

原工程的 ILA 在样点 524 至 1,004 之间记录了一次完整写操作。先数 24 个下降沿，再分出命令、地址和数据。独立工程改用固定的通道识别码，便于区分地址错误和模拟输出增益异常。

ILA probe0 · [27] arm · [26] SYNC · [25] SCLK · [24] MOSI · [23:0] word

[调试笔记](https://yancheng-wen.github.io/projects/ad5676r-lab.html)

## AD5676R Multichannel Output

For the PXIe analog output board I use distinct target codes to check channel addresses and compare the corresponding terminals with a scope.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

On sheet 4 I trace SYNC, SCLK and DIN, then GAIN, RSTSEL and reset. GAIN selects the gain and RSTSEL selects the reset code. Check the DAC pin and the board terminal separately because of analog conditioning.

SCLK toggles every ten cycles of the 100 MHz clock for a 5 MHz serial rate. VIO probe_out0 defaults to zero and holds the DAC in reset. Disconnect loads and check the range before setting it high. Clearing it restores reset.

dac_writer asserts SYNC low and sends 24 bits MSB first. Command 3 writes and updates the selected channel. Addresses run from 0 to 7 with codes 0x0100 through 0x0800. SYNC stays low through the last falling edge. Frames have a 1 ms idle interval.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

I shorten only the idle gap in simulation. Each bit still spans 20 cycles. The checker reconstructs eight frames at falling edges, compares words from 0x300100 through 0x370800 and verifies idle levels after disable. The plot shows the first frame.

WNS +5.977 ns · WHS +0.066 ns · LUT / FF / BRAM 1221 / 2150 / 2 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board.

The original ILA shows a full write between samples 524 and 1,004. Count 24 falling edges, then separate command, address and data. The standalone design uses fixed channel codes to distinguish addressing faults from analog gain errors.

ILA probe0 · [27] arm · [26] SYNC · [25] SCLK · [24] MOSI · [23:0] word

[Notes](https://yancheng-wen.github.io/en/projects/ad5676r-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
