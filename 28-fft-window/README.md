# 28-fft-window

## FFT 频谱分析与加窗处理

快速傅里叶变换把一段时域采样分解到离散频点。我在采集链路中用频谱区分主信号和带外分量。截取的记录不满整数周期时，单个正弦也会在相邻频点留下能量。这里对同一帧数据分别使用矩形窗和 Hann 窗，观察主瓣宽度和远端泄漏。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

T26 输入的 100 MHz 驱动 ROM、加窗逻辑和 FFT。板内 ROM 保存幅值为 12,000 码的正弦序列，重复播放相同记录，排除外部信号源漂移对两帧比较的影响。

沿用相位工程的 XFFT 配置，256 点、单精度浮点、基 2 突发、自然顺序输出。配置字为 1，选择正变换。自然顺序便于直接按输出序号标记频点。

矩形窗权重为 32,768，周期 Hann 权重为 16,384 × (1 − cos(2πn/256)) 取整。乘积算术右移 15 位，再转为浮点实部，虚部置零。输入遇到反压保持数据，只在末个输出握手完成后切换窗函数。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

XSim 核对两帧共 512 个输出的顺序、帧尾与谱峰。图以 1,536,000 为 0 dB。第 24 点幅值从约 64,308 降至 915。补偿 Hann 窗的相干增益后约为 1,830，仍明显更低。乘二无法消除半个频点偏移引起的峰值损失。

WNS +5.484 ns · WHS +0.044 ns · LUT / FF / BRAM 2799 / 5054 / 9 · DRC DPIP-1, DPOP-2, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

用 ILA 在 last 有效时触发，按窗标志区分两帧。只取有效拍，把高低两组数据按单精度浮点解释，再计算复数模长。先检查 17、18 两点，再比较第 24 点。

ILA probe0 · [74] Hann · [73] valid · [72] last · [71:64] bin · [63:32] Im · [31:0] Re

[调试笔记](https://yancheng-wen.github.io/projects/fft-window-lab.html)

## FFT Spectrum Analysis and Windowing

An FFT resolves a sample record into frequency bins. A single sinusoid spreads across bins when the record spans a fractional number of cycles. I compare rectangular and Hann windows on identical samples to examine main-lobe width and distant leakage.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

The 100 MHz clock on T26 drives the ROM, window logic and FFT. Replaying identical samples with a peak amplitude of 12,000 codes removes generator drift from the comparison.

The phase project’s XFFT configuration uses 256 points, single precision, radix-2 burst and natural output order. Configuration word 1 selects the forward transform. Output indices map directly to bins.

Weights are 32,768 or rounded 16,384 × (1 − cos(2πn/256)). The signed product shifts right by 15 before conversion to floating point with zero imaginary part. Input data holds under backpressure. The window changes after the final output handshake.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

XSim checks order, frame boundaries and peaks across 512 outputs. The plot uses 1,536,000 as 0 dB. Bin 24 falls from about 64,308 to 915, or 1,830 after Hann gain correction. Doubling cannot remove half-bin scalloping loss.

WNS +5.484 ns · WHS +0.044 ns · LUT / FF / BRAM 2799 / 5054 / 9 · DRC DPIP-1, DPOP-2, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Trigger ILA on valid last and separate frames by window flag. Decode both words as IEEE 754 single precision on valid beats and compute complex magnitude. Check bins 17 and 18 before comparing bin 24.

ILA probe0 · [74] Hann · [73] valid · [72] last · [71:64] bin · [63:32] Im · [31:0] Re

[Notes](https://yancheng-wen.github.io/en/projects/fft-window-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.
