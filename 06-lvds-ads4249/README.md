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

## 怎样判断采样窗口是否可信

1. 先看 ADC 返回的 DCO。没有 DCO 时，采样域 ILA 本身也无法运行。时钟正常后看 [41] 扫描使能请求（切回采样后仍为高），再看 [40] 扫描完成和 [39] 至少有一档通过，最后确认 [42] 已回到正常采样。

2. 每档用两路数据的高 12 位检查 AAA 与 555 交替。举例说，第 12 至 24 档连续通过，宽度就是 13，选中第 18 档。这个例子来自仿真。只有单档通过时，即使 good 置位也应检查裕量。

3. 若窗口为空，我会依次对照 SPI 测试码、差分对极性掩码、上下沿拼接和 IDELAYCTRL 校准。切回采样后再接入已知幅度的信号，分别核对两个通道。训练码通过并不能验证模拟前端增益。

## Reading the sampling window

1. Check the ADC DCO first. Without it the capture ILA cannot run. Next check the scan enable request on bit 41 (held high during sampling), scan completion on 40, at least one passing tap on 39 and normal mode on 42.

2. Each tap checks alternating AAA and 555 on the upper 12 bits of both channels. In simulation taps 12 through 24 give width 13 and center 18. Even with good asserted, a one-tap window warrants a margin check.

3. For an empty window check SPI test mode, pair inversion mask, edge assembly and IDELAYCTRL calibration. After switching back, apply a known signal to each channel. Training does not establish analog gain.

## 工程文件 / Source map

- RTL — adc_cfg.v · profile_writer.v · scan.v · serial_write.v · top.v
- IP — monitor.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
