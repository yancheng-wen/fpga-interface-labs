# 22-async-fifo

## 异步 FIFO 与跨时钟域传输

我用一段连续写入和一段暂停制造速率差，检查异步 FIFO 在写满、读空和指针回绕时的数据顺序。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

原理图第 3 页的 T26 时钟送入 Clock Wizard。板内演示使用同源 100 MHz 写时钟和 50 MHz 读时钟。仿真另用周期 10 ns、14 ns 的两个时钟，检查不同边沿关系。

深度 16 对应四位地址，额外一位区分回绕。每个方向用两级 ASYNC_REG 同步指针，对源指针到首级同步寄存器约束 10 ns 最大数据路径。两个时钟域分别同步释放复位。

本地二进制指针用于寻址。读侧下一个格雷码等于同步写指针时置空。写侧把同步读指针的格雷码最高两位取反后做相等比较来判断满。同步会引入延迟，刚读出一个字时写侧可能还会短暂保持满。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真共发起 128 次写请求。17 次被满标志阻止，111 个有效字全部按序读出并最终读空。波形以写时钟为横轴，empty 为仿真观察值。板上读域 ILA 单独观察出队。

WNS +7.388 ns · WHS +0.044 ns · LUT / FF / BRAM 1192 / 2142 / 4 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

读侧持续请求，写侧每 128 个写时钟切换一次写入和暂停。以 empty 下降沿触发，在非空期间比较队头与期望序号。空时存储器端口仍可能显示旧值，此时不能把它计作新数据。

ILA probe0 · [63] error · [62] empty · [61:32] expected · [31:0] head

[调试笔记](https://yancheng-wen.github.io/projects/async-fifo-lab.html)

## Asynchronous FIFO and Clock Crossing

I alternate bursts and idle periods to check ordering when the FIFO fills, drains and wraps.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The T26 clock on sheet 3 feeds Clock Wizard. Hardware uses related 100 MHz write and 50 MHz read clocks. Simulation uses separate clocks with 10 and 14 ns periods to vary edge alignment.

Sixteen locations need four address bits and one wrap bit. Two ASYNC_REG stages synchronize each pointer. The source-to-first-stage data path has a 10 ns maximum delay. Reset releases synchronously in each domain.

Binary pointers address memory. The next read Gray pointer matching the synchronized write pointer signals empty. For full detection the writer compares its next Gray pointer with the synchronized read pointer after inverting its two highest bits. Synchronizer latency can keep full asserted briefly after a read.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

Of 128 simulated write requests, 17 were blocked by full. All 111 accepted words drained in order. The plot samples empty on the write-clock timeline for simulation only. The hardware ILA runs on the read clock.

WNS +7.388 ns · WHS +0.044 ns · LUT / FF / BRAM 1192 / 2142 / 4 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

The reader continuously requests data. The writer alternates active and idle every 128 write cycles. Trigger on falling empty and compare the head with the expected sequence while nonempty. Ignore stale memory output when empty.

ILA probe0 · [63] error · [62] empty · [61:32] expected · [31:0] head

[Notes](https://yancheng-wen.github.io/en/projects/async-fifo-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
