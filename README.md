# LVDS 数据采集与对齐 / LVDS Capture and Alignment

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

我把示波器采集卡的一片双通道 ADC 单独接入 FPGA，用交替测试码确定两路数据都能稳定接收的采样位置。

I isolated one dual-channel ADC from the oscilloscope design and used an alternating test pattern to locate a common sampling point.

每通道用七对差分线发送 14 位样本。DCO 的上升沿和下降沿各携带一半数据。接收端按板上极性校正后重新拼接，取每路高 12 位做训练判定。

Seven differential pairs carry each 14-bit sample over two DCO edges. I correct the board polarity, reassemble each sample and use its top 12 bits for training.

原工程移动采样时钟，独立实验改为同步调整 14 条数据线的 IDELAYE2。每条都用 VAR_LOAD 装入同一个档位，寻找公共窗口。校准就绪和配置状态分别同步进入 DCO 域。

The original design shifts the clock. In this lab I load the same tap into 14 VAR_LOAD delay cells to find a common window. Calibration and configuration status cross into the DCO domain separately.

每档先留 12 拍稳定，再连续检查 20 拍。任一通道失配即淘汰该档。扫描器保存最长连续通过区间的中点，扫描成功后发送 0x2500 和 0x2B00 切回采样模式。

Each tap settles for 12 cycles before 20 checks. A mismatch on either channel rejects the tap. The scanner selects the midpoint of the widest passing interval, then writes 0x2500 and 0x2B00 to restore sampling.

我在测试平台注入两段有效区间 3–6 和 12–24，扫描器选中第 18 档。第二组仅 26–31 有效，选中第 29 档。第三组全部失败，good 保持为 0。图中为第一组的模拟输入与扫描结果。

I injected valid ranges 3–6 and 12–24. The scanner selected tap 18. With only 26–31 valid it selected 29. With no matches good stayed low. The plot shows the first simulated case.

我用 probe0[40] 触发扫描结束，对照 [39] 的通过标志、[38:34] 的档位与 [33:28] 的窗口宽度。进入正常采样后看 [27:14] 和 [13:0] 两路数据。仿真中的第 18 档只用于验证选点算法。

I trigger on probe0[40] and read pass [39], tap [38:34] and width [33:28]. Once streaming, I inspect both channels at [27:14] and [13:0]. Tap 18 is specific to the synthetic test.

[实验说明](https://yancheng-wen.github.io/projects/lvds-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/lvds-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
