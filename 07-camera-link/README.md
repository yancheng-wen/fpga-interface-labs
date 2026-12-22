# Camera Link 图像接收 / Camera Link Image Reception

Vivado 2019.2 · xc7vx690tffg1761-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/camera-link-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/camera-link-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +19.830 ns · WHS +0.057 ns · LUT / FF / BRAM 1258 / 2279 / 4 · DRC CFGBVS-1, PLCK-23, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

## Camera Link 图像接收

相机图像错行时，我先从 ILA 里数一行到底接收了多少组数据。下面按原 V7 工程的映射关系，核对字边界、行场标志和有效区间。

在原板捕获的记录中，FVAL 没有跳变，单看它无法定位行边界。把 LVAL 与 DVAL 一起看，才能分清两段有效数据和中间的空白。一个有效周期对应一组数据，像素数还取决于相机格式。

**上板条件**  要求 Base X 链路、40 MHz 字时钟和一致的端口映射。核对配置电压、采样相位及 E30 路由后，用 VIO 手动调整 BITSLIP。只检查接收与计数，不含原板自动校准、DDR 缓存和上位机成像。

### 原工程 ILA 中的两段完整行窗口

我从原 V7 工程的 hw_ila_data_1.ila 导出 ch_a_data[27:0]，按相同映射解析 4,096 拍。FVAL 始终为高，三标志同时有效共 3,328 拍。815–1838 和 2095–3118 两个完整窗口各 1,024 拍，中间间隔 256 拍。这段记录来自原板调试，只覆盖部分行。

相机输出固定测试图后，把 VIO 的 probe_out0 从 0 切到 1，再回到 0，每次只移动一位。用 ILA 核对 [63] 有效标志、[62] 滑位脉冲、[61:52] 列计数低十位、[51:24] 原始数据和 [23:0] 像素。最多检查七个字边界，均不匹配时，先核对位序和采样相位。

## Camera Link Image Reception

When image rows shift, I first count valid groups per line in the ILA. These notes follow word alignment, video flags and active intervals on the Virtex-7 camera board.

FVAL stays high throughout the original capture. LVAL and DVAL distinguish active lines from blanking. A valid cycle represents one group, whose pixel count depends on the camera format.

**Hardware**  Use a Base X link, 40 MHz word clock and matching port map. Check configuration voltage, sampling phase and E30 routing. Adjust BITSLIP manually via VIO. The receiver omits automatic deskew, DDR and host imaging.

### Two full line intervals in the original ILA

I decoded 4,096 words of ch_a_data[27:0] from the original V7 capture hw_ila_data_1.ila. FVAL stays high and 3,328 cycles have all flags asserted. Samples 815–1838 and 2095–3118 span 1,024 cycles each with a 256-cycle gap. This original board capture covers only part of a frame.

Enable the camera test pattern. Pulse VIO probe_out0 from 0 to 1 and back to 0 once per shift. Inspect valid [63], slip [62], column low bits [61:52], raw data [51:24] and pixels [23:0]. If none of the seven alignments works, check bit order and sampling phase.

## 从字时钟到有效行

1. 我先让相机持续输出固定测试图。40 MHz 字时钟由 MMCM 产生 280 MHz 串行采样时钟。四对数据线每对送出七位，得到 28 位。先确认字时钟稳定，再看原始字与拼接后的三组八位值。

2. 在原始字中，位 19、18、20 分别对应 FVAL、LVAL 和 DVAL。先数相邻两次 LVAL 上升沿之间的周期，再数三者同时为高的周期。行周期稳定但有效组数变化时，重点查 DVAL 间断和字边界。

3. 列计数在 LVAL 拉低时清零，DVAL 间断只暂停递增。ILA 只显示列号低十位，经过 1,024 组会回绕。判断换行要对照 LVAL，不能只看列号归零。

## From word clock to active lines

1. Start with a continuous test pattern. The MMCM derives 280 MHz sampling from the 40 MHz word clock. Four lanes contribute seven bits each. Check the clock, then compare the 28-bit word with the three reconstructed bytes.

2. Raw bits 19, 18 and 20 carry FVAL, LVAL and DVAL. Count cycles between rising LVAL edges, then count cycles with all three flags high. For stable line periods but changing valid counts inspect DVAL gaps and alignment.

3. LVAL low resets the column count. DVAL gaps only pause it. The ILA shows ten low column bits, so it wraps after 1,024 groups. Confirm line boundaries with LVAL.

## 工程文件 / Source map

- RTL — pixels.v · top.v
- IP — control.xci · monitor.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
