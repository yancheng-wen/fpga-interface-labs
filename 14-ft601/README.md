# 14-ft601

## FT601 USB 3.0 高速数据传输

我用递增数据代替采样源，让主机按字数发起读取，沿着总线换向和 FIFO 出队两个位置检查数据连续性。

### 硬件

xc7k325tfbg900-2 · constraints/top.xdc

沿原理图第 1 页核对 DATA、BE 和低有效控制线。FT601 提供 K28 上的接口时钟。读命令时 FPGA 释放总线并拉低 OE_N，写回时才驱动数据及四位字节使能。

两个时钟标称均为 100 MHz，但相位无关。我用 FIFO Generator 的独立时钟模式，深度 65,536 字，首字直通使队头在出队前就能送到总线。

fifo245 先使能读方向，再采命令低 28 位。TURN 留出一拍换向。写状态只有 TXE_N 为低且队列非空才同时产生写脉冲、出队和计数递减。最后一字完成后先释放总线。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

请求 32 字，交替插入主机忙和队列空。对照 WR_N 的低电平与两个阻塞条件，检查恰好完成 32 次写入。

WNS +3.094 ns · WHS +0.054 ns · LUT / FF / BRAM 1517 / 2482 / 62 · DRC RPBF-3, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

原工程采样点 8192 附近可见 TXE_N 和 WR_N 变低，随后方向探针改变。独立工程请把桥设为单通道 245 模式，用 D3XX 发送 20 00 00 00（十六进制），读取 128 字节。复位后首次应得到 0 至 31，下一次从 32 继续。

ILA probe0 · [67:60] RXF_N TXE_N OE_N RD_N WR_N drive pop empty · [59:32] remaining · [31:0] head

[调试笔记](https://yancheng-wen.github.io/projects/ft601-lab.html)

## FT601 USB 3.0 Data Transfer

I use a counter in place of the acquisition source and follow each host request through bus turnaround and FIFO reads.

### Hardware

xc7k325tfbg900-2 · constraints/top.xdc

On sheet 1, follow DATA, BE and the active-low strobes. The bridge supplies the clock on K28. The FPGA releases the bus and asserts OE_N for a command, then drives all four byte enables during writes.

Both clocks run at 100 MHz with independent phase. FIFO Generator uses independent clocks and 65,536 words. First-word fall-through presents the head before the read pulse.

fifo245 enables reads before sampling the low 28 command bits. TURN leaves one idle cycle. A write, FIFO pop and decrement occur together only when TXE_N is low and data is present. The last word releases the bus.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The test requests 32 words and inserts busy and empty intervals. WR_N must remain high during either stall. The checker counts exactly 32 writes.

WNS +3.094 ns · WHS +0.054 ns · LUT / FF / BRAM 1517 / 2482 / 62 · DRC RPBF-3, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

In the original capture TXE_N and WR_N go low around sample 8192, followed by the direction probe. In single-channel 245 mode send hex 20 00 00 00 via D3XX and read 128 bytes. Expect words 0–31 after reset and 32 onward on the next request.

ILA probe0 · [67:60] RXF_N TXE_N OE_N RD_N WR_N drive pop empty · [59:32] remaining · [31:0] head

[Notes](https://yancheng-wen.github.io/en/projects/ft601-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
