# RGMII/GMII 千兆通信 / RGMII/GMII Gigabit Ethernet

Vivado 2019.2 · xc7k325tffg900-2

Extract to a short, empty ASCII path. 在独立短英文目录执行以下命令。
```
vivado -mode batch -source scripts/create.tcl
vivado -mode batch -source scripts/simulate.tcl
cd CODEX
vivado -mode batch -source ../scripts/run.tcl
```
project/lab.xpr · rtl/top.v · rtl/engine.v · constraints/top.xdc · sim/tb.v · CODEX/trace.csv

Verify pinout, supply rails, clock routing and external I/O timing before hardware use. Simulation covers engine.v only. 上板前核实引脚、电源、时钟路由和外部时序。仿真覆盖核心逻辑。

我把千兆采集卡的 PHY 接口拆出来，在 FPGA 内把两拍半字节拼成一个字节，再沿原链路送回。这样可以把数据线和控制线的验证从 UDP 协议中分离出来。

I isolated the PHY interface from the acquisition card. The FPGA combines two nibbles into one byte and transmits it back without a UDP stack.

在千兆模式下，125 MHz 时钟每周期传输 8 位。上升沿采低四位和 DV，下降沿采高四位和 DV ⊕ ER。把两次控制采样异或，就能还原错误标志。

At 125 MHz, the rising edge carries the low nibble and DV. The falling edge carries the high nibble and DV XOR ER. XORing the two control samples recovers ER.

我沿用原板接收端的 30 档固定延时，用 SAME_EDGE_PIPELINED 对齐双沿数据。F15 按原板约束使用非专用时钟布线，换板时需复核 PHY 内部延时和收发时钟偏斜。

I kept the board’s fixed 30-tap input delay and aligned both edges with SAME_EDGE_PIPELINED. F15 uses the original non-dedicated clock route. Check PHY delays and clock skew for each board.

我用寄存器锁存接收字节与两个控制位，再把低四位和高四位分别接到 ODDR 的 D1、D2。另一个 ODDR 交替输出 1 和 0，转发发送时钟。

I register the byte and both control bits, then drive the low and high nibbles into ODDR D1 and D2. Another ODDR alternates one and zero to forward TXC.

我遍历 256 个字节和四种控制组合，逐项核对 GMII 解码和回送的两组引脚值。图中截取前 16 个周期，可直接对照两条控制线与 ER 的异或关系。

I checked GMII decoding and both outgoing edge values for 256 bytes and four control combinations. The first 16 cycles show how the two control samples determine ER.

只把 PHY 直连到专用测试端口，避免把回环接入交换网络。用 probe0[29] 触发有效数据，检查 [28] 错误位与 [27:20] 字节。将 [19:10] 与前一拍的 [9:0] 对照，定位半字节错序。

Connect only to an isolated test port to avoid network loops. Trigger on probe0[29], inspect error bit [28] and byte [27:20], then compare [19:10] with [9:0] one cycle earlier.

[实验说明](https://yancheng-wen.github.io/projects/rgmii-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/rgmii-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
