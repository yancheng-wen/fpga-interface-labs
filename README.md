# LMK04828 时钟配置 / LMK04828 Clock Configuration

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/lmk04828-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/lmk04828-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +5.847 ns · WHS +0.049 ns · LUT / FF / BRAM 1251 / 2152 / 4.5 · DRC RPBF-3, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

## LMK04828 时钟配置

在示波器采集卡上，我先确认 FPGA 能从独立时钟启动，再检查复位、SYNC 和 SPI 写入顺序。这里记录怎样把配置表与引脚上实际发送的命令一条条对上。

读代码时要看状态机在哪个索引退出。表中写了 140 项，实际执行的是索引 0 到 130。核对串行命令时，我把片选拉低到释放作为一个完整窗口，逐次检查 24 个上升沿。

**上板条件**  配置表对应示波器板的 LMK04828 时钟树，需匹配参考源、振荡器和输出接线。ILA 的完成标志只代表 SPI 写完，锁定和实际输出频率需分别检查。

### 区分写入完成和时钟锁定

我用 probe0[34] 的下降沿定位片选，再对照 [31:24] 的序号和 [23:0] 的命令。[37] 标记最后一条发送完成。判断实际锁定还需查看锁定指示，并在下游核对输出频率。

## LMK04828 Clock Configuration

On the oscilloscope card I first check the independent FPGA clock, then reset, SYNC and SPI ordering. I compare the register table with the words shifted onto the bus.

The state machine stops after index 130, so only 131 of 140 entries run. I count 24 rising edges in each active chip-select interval before comparing words.

**Hardware**  The profile targets the oscilloscope LMK04828 reference, oscillator and output wiring. The ILA completion bit indicates SPI completion only. Check lock and actual output frequencies separately.

### Write completion and clock lock

I trigger on the falling edge of probe0[34] and compare index [31:24] with command [23:0]. Bit [37] marks the last transfer. Check the lock indicator and downstream frequencies separately.

## 怎样从片选波形核对寄存器表

1. 我把 profile_writer.v 和 serial_write.v 分开看。前者选择寄存器和下一条命令，后者只负责串行移位。100 MHz 输入下，半周期计数为 10，SCLK 为 5 MHz。一次 24 位传输占 4.8 μs，片选窗口还包括边沿前后的留量。

2. 触发片选下降沿，先对照前两条 0x000090、0x000080。按 SCLK 上升沿从最高位开始拼回 24 位。若每个字都偏移一位，先核对第一位何时有效，再检查采样边沿。

3. ILA 的 SDIO 位是内部发送值。外部引脚在片选无效时释放。若第 131 次写入结束后下游仍没有时钟，分别检查参考输入、锁定指示、输出使能和分频配置，再实测目标输出。

## Checking the register table on the wire

1. profile_writer.v selects each command. serial_write.v shifts it out. With 100 MHz input and ten cycles per half-period, SCLK is 5 MHz. The 24 clock periods take 4.8 μs, plus chip-select margin.

2. Trigger on falling chip select. Compare 0x000090 and 0x000080 first. Reassemble 24 bits MSB first on rising SCLK. For a consistent one-bit shift, check first-bit setup and sampling edge.

3. The ILA sees the internal drive value. The external pin is released when chip select is inactive. If the clock is missing after write 131, inspect reference, lock indication, output enable and divider before measuring the output.

## 工程文件 / Source map

- RTL — profile_writer.v · serial_write.v · top.v
- IP — monitor.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
