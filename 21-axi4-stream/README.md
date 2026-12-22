# 21-axi4-stream

## AXI4-Stream 数据传输

我在递增样点和接收端之间加入一级缓冲，观察下游暂停时数据和帧尾怎样保持。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

T26 接原理图第 3 页的 100 MHz 时钟。数据源、缓冲和接收端都在同一时钟域。真实 ADC 若无法暂停采样，需要在前级配置合适的缓存并检查溢出。

32 位数据配一位帧尾标志。一级寄存器可吸收一拍停顿，不能消除持续的速率差。我用 ILA 同时观察输出端的握手、数据和累计接收数。

缓冲为空或本拍输出被取走时允许输入。若下游暂停且已有有效数据，寄存器保持不动。源端从零递增，每 16 个字组成一帧。接收端独立计数，逐拍检查数值和帧尾。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

测试持续 1024 个时钟周期，周期性拉低 TREADY，逐拍比较停顿前后的数据和 TLAST。数帧长时只统计握手成功的拍，不能直接数两次 TLAST 之间的时钟。

WNS +5.922 ns · WHS +0.060 ns · LUT / FF / BRAM 1138 / 2118 / 4 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

触发条件设为 TVALID 高且 TREADY 低。游标移到下次握手之前，确认 TDATA 和 TLAST 都没有变化。恢复后第一个字应与接收计数一致，最高错误位保持为零。

ILA probe0 · [63] error · [62] TVALID · [61] TREADY · [60] TLAST · [59:32] count · [31:0] TDATA

[调试笔记](https://yancheng-wen.github.io/projects/axi4-stream-lab.html)

## AXI4-Stream Data Transfer

I place one buffer between a sample counter and a receiver to observe payload and packet boundaries during stalls.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

T26 receives the 100 MHz clock on sheet 3. Source, buffer and receiver share that clock. A free-running ADC needs upstream storage and overflow monitoring when the receiver pauses.

A 32-bit word and one last flag share a register. This stage absorbs one beat but cannot compensate for a sustained rate mismatch. ILA captures the output handshake, data and accepted count.

The stage accepts input when empty or when its current output is consumed. A stalled valid beat holds the register. The source starts at zero and marks every sixteenth word. An independent receiver checks values and boundaries.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The 1024-cycle test periodically deasserts TREADY and compares data and TLAST across every stall. Count accepted beats between packet ends, not elapsed clock cycles.

WNS +5.922 ns · WHS +0.060 ns · LUT / FF / BRAM 1138 / 2118 / 4 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Trigger on high TVALID and low TREADY. Check that TDATA and TLAST hold through the next handshake. The resumed word should match the count with the error bit clear.

ILA probe0 · [63] error · [62] TVALID · [61] TREADY · [60] TLAST · [59:32] count · [31:0] TDATA

[Notes](https://yancheng-wen.github.io/en/projects/axi4-stream-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
