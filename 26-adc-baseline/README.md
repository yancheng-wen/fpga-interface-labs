# 26-adc-baseline

## ADC 基线测量与零偏校正

我把 500M 采集卡的基线测量思路整理成单通道示例，先测量静态偏移，再把后续样点移回零点附近。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

板内源由第 3 页的系统时钟驱动，交替生成 380 和 420。实际接入时应先确认 ADC 编码和零输入接法，多通道各自保存基线。本例只负责数字扣除，不调模拟偏置 DAC。

原工程 ch_average 按 11 位移位求均值。这里使用 2048 个有效样点、27 位有符号累加和 17 位差值。独立逻辑不依赖除法 IP，最后一级把越界结果限制到 16 位。

复位或 start 启动测量。busy 期间只数有效点，最后一个点加入总和后才锁存基线。下一有效拍开始输出校正值。用饱和代替截断，避免负溢出变成很大的正数。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真分别注入 +400 和 −400 零偏，插入无效拍，并验证正负饱和。图中截取第一次测量结束附近，校正结果加 20 后显示，0 和 40 分别代表 −20 和 +20。

WNS +5.646 ns · WHS +0.061 ns · LUT / FF / BRAM 1203 / 2102 / 4 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

触发 busy 下降沿。板内源均值应为 400，后续有效结果在 −20 和 +20 间交替。16 位计数器到达全一时重新测量，可连续观察两轮锁存值。

ILA probe0 · [63] busy · [62] tick · [61:48] n · [47:32] sample · [31:16] baseline · [15:0] corrected

[调试笔记](https://yancheng-wen.github.io/projects/adc-baseline-lab.html)

## ADC Baseline and Offset Correction

This single-channel example adapts baseline measurement from the 500M acquisition card. It estimates static offset before centering subsequent samples.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The clock on sheet 3 drives alternating codes 380 and 420. Verify ADC encoding and the zero-input connection before integration. Keep a separate baseline per channel. This example subtracts digitally and leaves analog bias untouched.

The original ch_average uses an 11-bit shift. This design accumulates 2048 accepted samples in 27 signed bits, then computes a 17-bit difference and clamps it to the signed 16-bit range.

Reset or start opens the measurement window. Only valid samples count while busy. The last sample enters the sum before the baseline latches. Correction begins on the next valid beat. Saturation prevents wraparound.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

Simulation exercises offsets of +400 and −400, missing beats and both saturation limits. Around the first handoff the plotted correction is shifted by 20, so 0 and 40 mean −20 and +20.

WNS +5.646 ns · WHS +0.061 ns · LUT / FF / BRAM 1203 / 2102 / 4 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Trigger on falling busy. Expect a mean of 400 followed by alternating −20 and +20. The 16-bit source counter starts another measurement at all ones, allowing repeated checks.

ILA probe0 · [63] busy · [62] tick · [61:48] n · [47:32] sample · [31:16] baseline · [15:0] corrected

[Notes](https://yancheng-wen.github.io/en/projects/adc-baseline-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.
