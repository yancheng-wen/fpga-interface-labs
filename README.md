# LVDS 数据采集与对齐 / LVDS Capture and Alignment

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/lvds-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/lvds-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +0.596 ns · WHS +0.057 ns · LUT / FF / BRAM 1475 / 2349 / 4.5 · DRC RPBF-3, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

## LVDS 数据采集与对齐

调试 ADS4249 时，先让 ADC 输出确定的交替码。这样可以先排除模拟输入的影响，再沿着差分极性、双沿拼接和采样窗口排查跳码。

两路中只要有一路错码，这一档就不能作为共同采样点。原板移动采样时钟，配套代码改为改变数据延时。两种方式都要找连续通过区间，档位数值不能直接照搬。

**上板条件**  仅连接第一片 ADS4249 的两个通道，要求匹配 LMK 配置、DCO 和差分极性。观察 good、窗口宽度和切回正常采样后的数据。仿真的第 18 档不是板上推荐值。

### 从训练码切换到采样值

我用 probe0[40] 触发扫描结束，对照 [39] 的通过标志、[38:34] 的档位与 [33:28] 的窗口宽度。进入正常采样后看 [27:14] 和 [13:0] 两路数据。仿真中的第 18 档只用于验证选点算法。

## LVDS Capture and Alignment

I start with the ADS4249 alternating pattern so the analog source does not affect the diagnosis. Then I check pair polarity, edge ordering and sampling margin.

A single error on either channel excludes that tap. The board design shifts the sampling clock while the example delays data. Both look for a continuous passing window, but their tap values are not interchangeable.

**Hardware**  Uses both channels of the first ADS4249. Match the LMK profile, DCO and pair polarity. Inspect good, window width and normal samples. The simulated tap 18 is not a board setting.

### From test patterns to samples

I trigger on probe0[40] and read pass [39], tap [38:34] and width [33:28]. Once streaming, I inspect both channels at [27:14] and [13:0]. Tap 18 is specific to the synthetic test.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
