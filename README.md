# fpga-ads127l18-lab

## ADS127L18 多通道采集

我在 PXIe 模拟量输入板上把寄存器初始化和采样接收分开检查。配置决定帧格式，接收逻辑决定八路数据是否落在同一采样时刻。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

第 5 页上，CS、SCLK 和 SDI 用于写配置，SDO 是读回线。DOUT0 至 DOUT7 承载样点，START 控制转换。第 10 页可继续追到板间连接器。我先区分 SPI 时钟与采样输出时钟，再检查两侧电压。

T26 输入 100 MHz，配置链复用原板的 23 组寄存器设置。C26 的 DCLK 按约 4.096 MHz 约束。原板使用非专用时钟路径，移植时优先换到时钟引脚，并根据器件和走线延时补齐输入约束。

我在上电后约 0.1 ms 释放 ADC 硬复位，约 1.5 ms 发起配置，完成后拉高 START。frame_rx 在 DCLK 下降沿检测帧同步上升，同时收下首位。第 32 位到达时八路一起锁存，每路高 8 位为状态，低 24 位按有符号数读取。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真给八条线分配不同的状态和数据，连续送三帧，检查每帧最后一位和 valid 同拍，逐一比较 24 个数据字。另计数 SPI 的 368 个采样沿，核对写入长度。

WNS +7.561 ns · WHS +0.034 ns · LUT / FF / BRAM 1484 / 3363 / 14.5 · DRC PLCK-12, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。

原板 ILA 在索引 1,437 和 2,219 处记录到七个可见数据字同时更新。这里仅按原图描述七路。独立工程把八路都接入 ILA，可在 FSYNC 上触发，向单路注入信号，检查通道次序与负半周符号。

ILA probe0 · [257] FSYNC · [256] valid · [32n+31:32n] CH n (n = 0…7)

[调试笔记](https://yancheng-wen.github.io/projects/ads127l18-lab.html)

## ADS127L18 Multichannel Acquisition

On the PXIe analog input board I check configuration and acquisition separately. Register writes define the frame format. The receiver determines whether all eight channels update together.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Sheet 5 separates CS, SCLK, SDI and SDO from the eight DOUT lines and START. Sheet 10 continues to the connector. I distinguish the SPI clock from the returned data clock before checking bank voltages.

T26 supplies 100 MHz. The SPI engine retains the original 23 register writes. C26 carries DCLK at about 4.096 MHz. This board uses a non-dedicated clock route. Prefer a clock-capable pin and derive input delays for the target board.

I release hardware reset after about 0.1 ms and start configuration at 1.5 ms. START rises after completion. On falling DCLK edges, frame_rx detects rising FSYNC and captures the first bit. Bit 32 commits all lanes together. Each word contains eight status bits above a signed 24-bit sample.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

Three frames carry distinct status and data patterns on all eight lanes. The checker compares 24 words and verifies valid at the final bit. It also counts 368 SPI sampling edges to check the transfer length.

WNS +7.561 ns · WHS +0.034 ns · LUT / FF / BRAM 1484 / 3363 / 14.5 · DRC PLCK-12, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board.

At indices 1,437 and 2,219 all seven visible words changed together in the original capture. The standalone probe includes all eight. Trigger on FSYNC and drive one channel at a time to check order and negative polarity.

ILA probe0 · [257] FSYNC · [256] valid · [32n+31:32n] CH n (n = 0…7)

[Notes](https://yancheng-wen.github.io/en/projects/ads127l18-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
