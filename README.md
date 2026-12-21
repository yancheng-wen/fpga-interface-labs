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

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
