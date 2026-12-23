# 27-dds-sine

## DDS IP 核正弦波生成

直接数字频率合成（DDS）把相位步进转换为一串等间隔的波形采样值。我在 PXIe 模拟量输出中用它生成可调频信号。这里从数字端观察相位和正弦码，分开检查频率设置与后级 DAC 输出。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

板载 100 MHz 时钟由 T26 输入。计数器每 10 拍翻转一次分频寄存器，经 BUFG 分发到 DDS 和 ILA。约束中声明 20 分频生成时钟，检查时注意区分半周期与完整周期。

沿用 PXIe 模拟量输出工程的 DDS Compiler 配置，选择正弦输出，同时保留相位端口。步进和偏移均可编程，便于用相位回卷位置核对周期。

启动稳定后发出一拍配置脉冲。配置字 0x00000400 的高 16 位是零偏移，低 16 位是步进。等输出有效再读取有符号正弦码，避免把流水线启动时间算入周期。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

XSim 调用实际 DDS IP，跳过前 100 拍，再连续核对 192 点的相位和正弦值。以 32,767 × sin(相位角) 为参考，容差为 16 码。图中正弦码加了 32,768，便于和无符号相位同轴比较。

WNS +8.640 ns · WHS +0.058 ns · LUT / FF / BRAM 1125 / 2035 / 9.5 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

用 ILA 在相位回卷处定位，检查相邻两次回卷相隔 64 个有效点，再看正弦过零与峰值的位置。这里观察的是数字码，模拟幅度还取决于 DAC 参考电压和调理电路。

ILA probe0 · [33] cfg · [32] valid · [31:16] phase · [15:0] sine

[调试笔记](https://yancheng-wen.github.io/projects/dds-sine-lab.html)

## DDS IP Core for Sine Generation

Direct digital synthesis (DDS) generates uniformly spaced waveform samples from a phase increment. I use it for tunable signals in PXIe analog output. Observing digital phase and sine codes isolates frequency control from the DAC.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The 100 MHz input on T26 toggles a divider every ten clocks. A BUFG distributes the resulting 5 MHz clock to the DDS and ILA. The generated clock constraint uses a full divide of 20.

I retained the PXIe output design’s DDS Compiler settings with sine and phase outputs. Programmable increment and offset make it easy to check the period at phase wrap.

After startup, a one-cycle pulse loads 0x00000400. The upper half sets zero offset and the lower half sets the increment. Read signed sine codes only when valid to exclude pipeline startup.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

XSim runs the DDS IP, skips 100 clocks and checks 192 phase and sine samples against 32,767 × sin(angle) with a tolerance of 16 codes. The plot adds 32,768 to the sine codes to share the unsigned phase axis.

WNS +8.640 ns · WHS +0.058 ns · LUT / FF / BRAM 1125 / 2035 / 9.5 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Locate two phase wraps in ILA and count 64 valid samples between them. Check zero crossings and peaks against phase. Analog amplitude also depends on the DAC reference and conditioning circuit.

ILA probe0 · [33] cfg · [32] valid · [31:16] phase · [15:0] sine

[Notes](https://yancheng-wen.github.io/en/projects/dds-sine-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.


### [从 DDS 到 AD9767 · 数字输出联调 / DDS to AD9767 · Digital output](./dac-study/)

原工程由 100 MHz 产生 125 MHz，但 DDS 和写时钟原先分属两个时钟域。修订版让两者共用 125 MHz，在时钟锁定后提供配置字。14 位相位、步进 666，对应 125 MHz × 666 / 16384，约 5.081 MHz。输出总线取低 14 位。
