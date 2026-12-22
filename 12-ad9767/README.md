# fpga-ad9767-lab

## AD9767 波形输出

在相位解算卡上，连续相位经过映射后送到 DAC。我用有明确转折点的三角波替代相位结果，把波形生成、数据引脚和外部采样时钟分开检查。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

第 12 页能看到 AD9767 与 DAC_SLEEP。沿第 10 页的时钟分配和第 15 页的连接器追线，板上的写入时钟由外部时钟树提供。工程使用 LMK04828 和 A 通道，FPGA 输出 14 位数据和休眠控制。

Clocking Wizard 从 100 MHz 产生 10 MHz 配置时钟。SPI 使用相位板的寄存器表。配置写完且 VIO probe_out0 为 1 时才退出休眠。写完寄存器不代表时钟已锁定，启用前我会测量实际写时钟。

triangle_wave 每 16 个系统时钟更新一次。10 位相位计数器的最高位控制方向，低九位折返后乘 8，加 6,144 得到输出码。每周期 1,024 次更新，理论重复频率约 6.104 kHz。该频率来自数字序列，不能当作 DAC 采样率。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真比较两个周期共 2,048 个码值，最低 6,144，最高 10,232。撤销使能时内部码回到 8,192。图中横轴按更新序号排列。

WNS +5.719 ns · WHS +0.069 ns · LUT / FF / BRAM 1327 / 2219 / 1 · DRC RPBF-3, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。

原相位板 ILA 同时记录了映射码和 DAC 总线。图中反映数字侧变化。独立工程先空载核对 D0 至 D13 和写时钟，再用示波器观察模拟端。码值保持多拍仍需检查跨时钟采样窗口，尤其是多位同时翻转的位置。

ILA probe0 · [15] arm · [14] DAC_SLEEP · [13:0] da1_data

[调试笔记](https://yancheng-wen.github.io/projects/ad9767-lab.html)

## AD9767 Waveform Output

The phase card maps continuous phase to DAC codes. I substituted a triangle wave with known turning points to isolate waveform generation, parallel wiring and the external sample clock.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Sheet 12 shows the AD9767 and DAC_SLEEP. Sheets 10 and 15 show the clock tree and connector. The board supplies the write clock externally. The design uses the LMK04828 and channel A. The FPGA drives 14 data bits and sleep control.

Clocking Wizard derives a 10 MHz configuration clock from 100 MHz. SPI uses the phase board register table. Sleep clears only after the write sequence finishes and VIO probe_out0 is high. Check the physical write clock separately before enabling output.

triangle_wave advances once every 16 system cycles. The high phase bit sets direction. I fold the lower nine bits, multiply by eight and add 6,144. At 1,024 updates per period the pattern repeats at about 6.104 kHz. This is the code pattern frequency, distinct from the DAC sample rate.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The simulation checks 2,048 codes over two periods, from 6,144 to 10,232. Disabling the generator restores internal code 8,192. The horizontal axis counts updates.

WNS +5.719 ns · WHS +0.069 ns · LUT / FF / BRAM 1327 / 2219 / 1 · DRC RPBF-3, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board.

The original phase-card ILA shows mapped codes and the DAC bus on the digital side. With the load disconnected, check D0 to D13 and the write clock, then observe the analog output. Even with repeated codes, verify timing at transitions where multiple bits change.

ILA probe0 · [15] arm · [14] DAC_SLEEP · [13:0] da1_data

[Notes](https://yancheng-wen.github.io/en/projects/ad9767-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
