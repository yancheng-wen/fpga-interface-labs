# 25-adc-decimation

## ADC 数据抽取与滑动平均

我把示波器采集链路中的降速处理拆开，分别观察每个窗口的平均值和真正写入下一级的样点。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

原理图第 3 页的系统时钟驱动内部测试源。这里从 ADC 解串后的有符号样点开始，省去外部转换器。接入实际采集链路时，将 sample 和 valid 一起接到同一时钟域。

八点窗口用寄存器保存，20 位有符号中间量容纳加新值和减旧值。用有效脉冲做四倍抽取，逻辑仍运行在 100 MHz。输入连续时每秒输出 2500 万个有效样点。

每次接收一个新样点，更新和等于旧和加新值减最早的样点。算术右移三位得到均值，负数向下取整。前八个有效点填满窗口，随后第 8、12、16 个有效点依次输出，输入空拍不推进指针。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真逐窗重新求和，检查 256 拍中的空拍、满量程正负输入及输出节拍。图示前 160 拍，输入和均值都上移 16384 码方便比较。阶跃到来后，旧样点逐个退出，均值经历一段斜坡。

WNS +5.575 ns · WHS +0.058 ns · LUT / FF / BRAM 1185 / 2072 / 4 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

板内源在正负 10000 上叠加交替的正负 4000。用 tick 触发，检查稳定段是否消除交替分量，并数相邻输出相距几拍。ILA 中的原始输入与寄存后的均值相差一个更新周期。

ILA probe0 · [48] tick · [47:32] n · [31:16] sample · [15:0] mean

[调试笔记](https://yancheng-wen.github.io/projects/adc-decimation-lab.html)

## ADC Decimation and Moving Average

I separate the moving average from rate reduction to show which samples enter the next stage of a scope pipeline.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The system clock on sheet 3 drives an internal source. The design starts at signed samples after deserialization. Connect sample and valid in the same clock domain when integrating an ADC.

Eight registers hold the window. A signed 20-bit intermediate covers addition and subtraction. A clock enable implements 4:1 decimation at 100 MHz, yielding 25 million outputs per second for continuous input.

Each accepted sample adds the newest value and removes the oldest. An arithmetic shift by three rounds toward negative infinity. Output strobes occur at accepted samples 8, 12, 16 and so on. Idle cycles leave the pointer unchanged.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

A reference sum checks each window over 256 cycles including gaps and signed extremes. The first 160 cycles are plotted with both traces shifted up by 16384 codes. A step produces a ramp as old samples leave the window.

WNS +5.575 ns · WHS +0.058 ns · LUT / FF / BRAM 1185 / 2072 / 4 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

The board source adds alternating ±4000 to levels of ±10000. Trigger on tick and check cancellation on a plateau and spacing between outputs. Allow one update cycle between the live input and registered result.

ILA probe0 · [48] tick · [47:32] n · [31:16] sample · [15:0] mean

[Notes](https://yancheng-wen.github.io/en/projects/adc-decimation-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.
