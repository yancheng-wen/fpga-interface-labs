# 18-lmh6401

## LMH6401 可编程增益放大器控制

我用同一对时钟和数据线控制四路模拟前端，通过独立片选改变其中一路的衰减设置。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

在示波器底板原理图第 10、11 页追踪前端与控制网络。E26、D24 分别输出 SCLK 和 SDI。四根低有效片选独立控制器件，共用总线时只允许一根有效。

100 MHz 时钟每十拍翻转一次 SCLK，得到 5 MHz。VIO 输出 9 位，高位为提交信号，中间两位选通道，低六位给出 0 到 32 的衰减码。无需改动 RTL 即可切换通道。

上电按通道依次发送 0x0220、0x0427、0x0545。每帧高位先行，16 位发送完成后释放片选。运行时只改地址 0x02。初始化期间和帧间保护时间内不接收新命令。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

检查四路共 12 个初始化帧，再把通道 2 的衰减码改为 12，期望收到 0x020C。最后提交 40，确认不会发出越界帧。图中显示通道 0 的初始化。

WNS +6.163 ns · WHS +0.053 ns · LUT / FF / BRAM 1218 / 2181 / 2 · DRC CFGBVS-1, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

保持输入频率、幅度和终端阻抗不变。初始化结束后依次写 VIO 0x08C、0x18C、0x08C，每步单独提交。用 CS2 下降沿触发检查 0x020C，再比较四路 ADC 峰峰值，排查误选通道。此处给出操作步骤，图中为数字仿真。

ILA probe0 · [31:23] VIO · [22] busy · [21:18] CS_N · [17] SCLK · [16] SDI · [15:0] word

[调试笔记](https://yancheng-wen.github.io/projects/lmh6401-lab.html)

## LMH6401 Programmable Gain Control

I share a serial clock and data line across four analog front ends and select one amplifier at a time.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Follow the front end and control nets on sheets 10 and 11. E26 drives SCLK and D24 drives SDI. Only one of the four active-low selects may assert at a time.

The 100 MHz clock toggles SCLK every ten cycles for 5 MHz. VIO bit 8 submits a command, bits 7–6 select the channel and bits 5–0 carry an attenuation code from 0 through 32.

Each channel receives 0x0220, 0x0427 and 0x0545 at startup. Each 16-bit frame shifts MSB first before chip select releases. Runtime writes target 0x02. Commands during initialization or the interframe guard are ignored.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

After twelve startup frames, channel 2 receives code 12 as 0x020C. The out-of-range value 40 must generate no frame. The plot shows channel 0 startup.

WNS +6.163 ns · WHS +0.053 ns · LUT / FF / BRAM 1218 / 2181 / 2 · DRC CFGBVS-1, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Keep frequency, amplitude and termination fixed. After startup apply 0x08C, 0x18C and 0x08C as separate VIO updates. Trigger on falling CS2, check 0x020C and compare all four ADC peak-to-peak readings for unintended changes. The plotted trace is digital simulation.

ILA probe0 · [31:23] VIO · [22] busy · [21:18] CS_N · [17] SCLK · [16] SDI · [15:0] word

[Notes](https://yancheng-wen.github.io/en/projects/lmh6401-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.


### [单通道 SPI · 从片选定位一帧 / Single-channel SPI · Locate a frame](./spi-study/)

我在 Artix-7 上先单独观察一路。50 MHz 时钟每五拍翻转一次 SCLK，完整周期为十拍，即 5 MHz。增益上限 26 dB，目标降到 20 dB 时衰减码为 6。对照地址 0x02 和数据 0x06，比单看模拟幅度更容易排查位序。
