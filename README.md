# Camera Link 图像接收 / Camera Link Image Reception

Vivado 2019.2 · xc7vx690tffg1761-2

Extract to a short, empty ASCII path. 在独立短英文目录执行以下命令。
```
vivado -mode batch -source scripts/create.tcl
vivado -mode batch -source scripts/simulate.tcl
cd CODEX
vivado -mode batch -source ../scripts/run.tcl
```
project/lab.xpr · rtl/top.v · rtl/engine.v · constraints/top.xdc · sim/tb.v · CODEX/trace.csv

Verify pinout, supply rails, clock routing and external I/O timing before hardware use. Simulation covers engine.v only. 上板前核实引脚、电源、时钟路由和外部时序。仿真覆盖核心逻辑。
Check CFGBVS and CONFIG_VOLTAGE against the actual board before bitstream generation. 核对实际板卡配置电压。

我从 V7 相机工程中保留 Base 模式的 X 链路和像素映射，用 7 系列原语重写接收端，沿着一行图像检查数据从串行输入变成三路 8 位值的过程。

I kept the X link and pixel mapping from the Virtex-7 camera design and rebuilt the receiver with 7-series primitives. I follow a line of data from serial inputs to three 8-bit values.

相机送出 40 MHz 随路时钟。四对数据线每对每周期串行传输 7 位，合并成 28 位。其中 24 位承载数据，另有 FVAL、LVAL、DVAL 和一个保留位。

The camera forwards a 40 MHz clock. Four pairs carry seven bits each per cycle. The 28-bit word contains 24 data bits, FVAL, LVAL, DVAL and one spare bit.

MMCM 将 40 MHz 乘 21 得到 840 MHz，再除以 3 和 21。四路 ISERDESE2 共用时钟。固定的 E30 引脚使用非专用参考时钟路由，实际采样相位需结合板上时钟偏斜核对。

The MMCM multiplies 40 MHz by 21 and divides 840 MHz by 3 and 21. All deserializers share these clocks. E30 uses a non-dedicated reference route, so check sampling phase against board skew.

通过 VIO 上升沿让四路同步滑移一位以调整字边界。A 由 [22:21] 与 [5:0] 拼成，B 取 [24:23] 与 [11:6]，C 取 [26:25] 与 [17:12]。只有三个有效标志同时为高时列计数才递增。

A rising VIO request slips all lanes together. A combines [22:21] and [5:0], B combines [24:23] and [11:6], and C combines [26:25] and [17:12]. The column advances only when all three flags are high.

我在两行中各送入 16 组有效数据，并在行内插入 DVAL 低电平。仿真逐组核对 32 组映射，检查无效拍不计数、换行清列和帧结束复位。

I injected 16 valid groups per line with a DVAL gap in each line. The test checks all 32 mappings, pauses, column resets and the frame boundary.

我从原 V7 工程的 hw_ila_data_1.ila 导出 ch_a_data[27:0]，按相同映射解析 4,096 拍。FVAL 始终为高，三标志同时有效共 3,328 拍。815–1838 和 2095–3118 两个完整窗口各 1,024 拍，中间间隔 256 拍。这段记录来自原板调试，只覆盖部分行。

I decoded 4,096 words of ch_a_data[27:0] from the original V7 capture hw_ila_data_1.ila. FVAL stays high and 3,328 cycles have all flags asserted. Samples 815–1838 and 2095–3118 span 1,024 cycles each with a 256-cycle gap. This original board capture covers only part of a frame.

[实验说明](https://yancheng-wen.github.io/projects/camera-link-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/camera-link-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
