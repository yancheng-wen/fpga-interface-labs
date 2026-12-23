# 单通道 SPI · 从片选定位一帧 · Single-channel SPI · Locate a frame

我在 Artix-7 上先单独观察一路。50 MHz 时钟每五拍翻转一次 SCLK，完整周期为十拍，即 5 MHz。增益上限 26 dB，目标降到 20 dB 时衰减码为 6。对照地址 0x02 和数据 0x06，比单看模拟幅度更容易排查位序。

I first inspect one Artix-7 channel. SCLK toggles every five cycles of 50 MHz, giving 5 MHz. A 20 dB target is 6 dB below the 26 dB maximum. Checking register 0x02 and data 0x06 helps isolate bit-order errors.

原始捕获中 CS 在第 1032 点拉低、第 1193 点释放。2048 点内 SDO 始终为高。本例保留旧状态机，read_en 为高走写分支，读分支仍发同一地址字节，仅用于观察时序，不能作为已验证的寄存器读回。原板 XDC 使用 LVCMOS33，移植前先核对电平转换和器件允许电压。

CS falls at sample 1032 and rises at 1193. SDO stays high across all 2,048 samples. The historical FSM writes when read_en is high and sends the same address byte on the read branch. Use it for timing inspection only. The original XDC specifies LVCMOS33. Check level translation and device limits before wiring.

## Vivado 2019.2 · xc7a35tfgg484 / LMH6401_Gain_Control

来源 / Source · spi_test

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



capture.csv 为原始 ILA 文件中所选信号的完整采样窗口。Selected signals from the original ILA capture, before revisions.

[TI LMH6401, §9.5](https://www.ti.com/lit/ds/symlink/lmh6401.pdf) · Check level translation before connecting the 3.3 V FPGA bank.

Historical routed WNS / WHS (ns) · 17.082 / .162 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
