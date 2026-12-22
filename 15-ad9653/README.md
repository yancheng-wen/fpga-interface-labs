# 15-ad9653

## AD9653 四通道串行 LVDS 采集与对齐

我用随路时钟恢复四路采样字，再通过帧时钟和已知码型分辨采样偏移、位序和极性问题。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

按原工程 XDC 和接收逻辑整理板级连接。DCO、FCO 正端接 D26、H30。B0、D1 在接收端反相，换板时应逐对检查 P/N。下表按实际管脚列出，不能照搬其他型号 ADC 的走线。

Clock Wizard 从 100 MHz 产生 200 MHz 校准参考。DCO 按 4 ns 约束，BUFIO 供 IDDR，BUFR 供拼字逻辑。VIO 输出 0 至 7 调节 A0 到 D1，8 和 9 调节 DCO、FCO。设置五位抽头值后将输出 10 的对应位置一再清零。

word_align 从 00 到 11 的跳变开始接收，依次检查 11、11、00、00。两条线各移入两位，第四拍同时提交高低字节。帧模式中断就丢弃当前字，下一次边界再开始。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

连续输入 12 帧，第 5 帧第二拍故意改为 01。该帧没有 valid，随后恢复。其余 11 帧逐字对照，仿真覆盖 IDDR 之后的拼字逻辑。

WNS +0.588 ns · WHS +0.056 ns · LUT / FF / BRAM 1437 / 2682 / 4 · DRC CFGBVS-1, RPBF-3, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

原工程的 FCO 在 0 和 3 之间切换，A 通道有效脉冲可用来核对字周期。移植时先看 VIO 输入 0 的校准完成标志，再用固定码扫描各路抽头，记录连续正确区间并选中点。最后用变化码检查高低字节。

ILA probe0 · [66:65] FCO · [64] valid A · [63:0] A / B / C / D

[调试笔记](https://yancheng-wen.github.io/projects/ad9653-lab.html)

## AD9653 Serial LVDS Capture and Alignment

I recover four sample streams and use the frame clock and known patterns to distinguish timing, bit order and polarity errors.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The wiring follows the project XDC and receiver. DCO and FCO use D26 and H30 on their positive legs. The receiver inverts B0 and D1. Check each pair against the target board.

Clock Wizard derives the 200 MHz delay reference from 100 MHz. DCO has a 4 ns constraint. BUFIO drives IDDR and BUFR clocks the assembler. VIO outputs 0–7 set A0 through D1, 8–9 set DCO and FCO. Set the five-bit tap and pulse its load bit on output 10.

word_align detects the 00 to 11 transition and checks 11, 11, 00, 00. Each lane shifts in two bits per cycle. The fourth cycle commits both bytes. A malformed frame is dropped until the next boundary.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

Frame five of twelve has 01 on its second cycle. It produces no valid pulse. The checker compares the other eleven words after IDDR, including the first recovered frame.

WNS +0.588 ns · WHS +0.056 ns · LUT / FF / BRAM 1437 / 2682 / 4 · DRC CFGBVS-1, RPBF-3, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

The original FCO alternates between 0 and 3. Compare the interval between A-valid pulses with the frame period. Check calibration on VIO input 0, sweep each delay with a fixed pattern and choose the center of the stable interval. Use changing values to verify byte order.

ILA probe0 · [66:65] FCO · [64] valid A · [63:0] A / B / C / D

[Notes](https://yancheng-wen.github.io/en/projects/ad9653-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. Only configuration files are provided. scripts/create.tcl recreates debug and clock IP and the SGMII core where applicable. JESD204B imports its two receiver XCI files directly. No generated vendor HDL is bundled.
