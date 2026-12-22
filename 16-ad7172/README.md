# 16-ad7172

## AD7172 高精度 ADC 数据采集

我沿着复位、器件识别、通道配置和转换读取，核对同一根引脚怎样交替提供就绪标志和采样数据。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

按接线约束，C27 选中器件，H26 输出串行时钟，D28 发送命令。K26 在片选有效时既指示就绪，又返回数据。核对数字供电后再接线，参考电压需要单独确认。

Clock Wizard 输出 50 MHz，主机每 25 拍翻转一次 SCLK，得到 1 MHz。配置完成后留出 150 万拍即 30 ms，再按 RDY 判断何时读取。换滤波设置时重新核算建立时间。

先送 128 个 1 复位串行接口，发 0x47 核对 ID 的高 12 位为 0x00D。八次写入中，0x10 写 0x8001 选择 AIN0 和 AIN1，0x02 写 0x0040 使能附加状态。0x44 后读 32 位，前 24 位是样值，末字节低四位为通道号。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

引脚模型回送 0x00D1，逐位检查八个写帧。第一帧 0x12345600 应给出样值 0x123456 和通道 0。第二帧 0x65432140 用于检查错误标志。

WNS +16.247 ns · WHS +0.044 ns · LUT / FF / BRAM 1229 / 2142 / 2.5 · DRC CFGBVS-1, IOSR-1, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

原板记录在采样点 93816 附近出现 DOUT 跳变。这里展示串行应答。独立工程用 valid 上升沿触发，再读通道号和错误位。测量精度需用已知输入和参考源另行核对。

ILA probe0 · [39:36] CS SCLK DIN DOUT · [35:32] configured ID valid error · [31:28] state · [27:24] CH · [23:0] data

[调试笔记](https://yancheng-wen.github.io/projects/ad7172-lab.html)

## AD7172 Precision ADC Acquisition

I trace reset, identification, channel setup and conversion reads to see how one pin carries readiness and serial data.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The board constraints place chip select on C27, SCLK on H26 and DIN on D28. K26 carries readiness and data while selected. Verify the digital supply and analog reference separately.

Clock Wizard supplies 50 MHz. Toggling SCLK every 25 cycles yields 1 MHz. After setup the controller waits 1.5 million cycles (30 ms) and checks RDY. Revisit settling time when changing filters.

Send 128 ones, then 0x47 and check the upper 12 ID bits for 0x00D. The eight writes include 0x8001 at 0x10 for AIN0/AIN1 and 0x0040 at 0x02 for appended status. After 0x44 read 24 data bits and a status byte whose low nibble identifies the channel.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The pin model returns 0x00D1 and checks eight writes bit by bit. The first response 0x12345600 yields sample 0x123456 on channel 0. The second, 0x65432140, verifies error reporting.

WNS +16.247 ns · WHS +0.044 ns · LUT / FF / BRAM 1229 / 2142 / 2.5 · DRC CFGBVS-1, IOSR-1, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

The original board trace shows DOUT activity near sample 93816. It captures a serial response. Trigger the standalone design on valid and inspect channel and error. Assess precision separately with a known input and reference.

ILA probe0 · [39:36] CS SCLK DIN DOUT · [35:32] configured ID valid error · [31:28] state · [27:24] CH · [23:0] data

[Notes](https://yancheng-wen.github.io/en/projects/ad7172-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
