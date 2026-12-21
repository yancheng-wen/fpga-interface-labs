# LMK04828 时钟配置 / LMK04828 Clock Configuration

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

我从四通道示波器采集卡中提取时钟配置序列，保留原板上电复位、SYNC 和串行写入的先后关系。

I extracted the clock configuration sequence from the four-channel oscilloscope, preserving the order of reset, SYNC and serial writes.

配置逻辑使用独立的系统时钟启动。这样即使采样时钟尚未建立，FPGA 也能控制时钟芯片。每条命令包含 16 位读写与地址字段和 8 位数据。

The controller starts from an independent clock so it can program the clock chip before sampling clocks exist. Each word contains 16 control and address bits followed by eight data bits.

100 MHz 系统时钟每计 10 拍翻转一次 SCLK，得到 5 MHz。写入时在下降沿切换数据，接收端在上升沿采样。片选无效时释放 SDIO，本实验只写不读。

SCLK toggles every ten 100 MHz cycles for a 5 MHz bus. Data changes on falling edges and is sampled on rising edges. SDIO is released between writes. The lab does not read registers.

原工程表中有 140 项，但状态机实际在索引 130 写完后退出。我按执行路径保留 131 项，从 0x000090、0x000080 开始，以 0x018900 结束。

The original table contains 140 entries, but execution stops after index 130. I retained the 131 executed writes, starting with 0x000090 and 0x000080 and ending with 0x018900.

我在仿真中缩短等待时间和分频计数，按 SCLK 上升沿重新拼出每个 24 位字，与 profile.hex 逐项比较。全部一致。下图展示首条命令及片选间隔，横轴为加速仿真周期。

I shortened the wait and divider in simulation, reconstructed every 24-bit word on SCLK rising edges and matched all 131 against profile.hex. The trace shows the first write and the gap before the next one in accelerated cycles.

我用 probe0[34] 的下降沿定位片选，再对照 [31:24] 的序号和 [23:0] 的命令。[37] 标记最后一条发送完成。判断实际锁定还需查看锁定指示，并在下游核对输出频率。

I trigger on the falling edge of probe0[34] and compare index [31:24] with command [23:0]. Bit [37] marks the last transfer. Check the lock indicator and downstream frequencies separately.

[实验说明](https://yancheng-wen.github.io/projects/lmk04828-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/lmk04828-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
