# DDR3 突发读写与数据校验 / DDR3 Burst Transfers and Data Verification

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/ddr3-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/ddr3-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +0.447 ns · WHS +0.056 ns · LUT / FF / BRAM 11681 / 9812 / 2 · DRC REQP-1709, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

## DDR3 突发读写与数据校验

在采集卡上排查波形错位，我先看 MIG 校准，再看写响应和读回拍号。这里记录怎样用一段已知数据，分清地址、握手和数据错误。

校准完成只说明物理接口完成了训练。再确认写地址与写数据分别被接收，读回时逐拍对比轮次、拍号和字内位置。第 6 拍翻转一位是仿真注入的对照故障。

**上板条件**  板测会循环覆盖起始 1 KiB。仅适用于匹配的 64 位 DDR3 板。更换颗粒或 DQ/DQS 分组时，需在 MIG 中同步调整 ip/mig_b.prj。观察 ILA 校准位和通过轮数。

### 我怎样设置 ILA 触发条件

我在 MIG 用户时钟域接入了一组 32 位 ILA 探针。先看 probe0[31] 判断校准是否完成，再用 [30:28] 设置触发条件。捕获正常回读时选 5，排查错误时选 6。出错后，[27:24] 保留出错的拍号，[23:16] 记录已通过的轮数，每 256 轮回绕一次。结合低 16 位的握手和响应信号，就能区分写响应异常和读回校验失败。每轮测试都会覆盖 DDR3 起始的 1 KiB，使用时需避开业务数据。

## DDR3 Burst Transfers and Data Verification

When a capture shifts, I check MIG calibration, write responses and read beat numbers in that order. A known pattern helps separate addressing, handshake and data faults.

Calibration only establishes the physical link. Check acceptance of the write address and data separately. Compare pass, beat and lane on readback. The bit flip on beat six is a simulation control.

**Hardware**  The test overwrites the first KiB repeatedly. Check the 64-bit DDR3 layout and adjust ip/mig_b.prj in MIG if parts or byte lanes change. Observe calibration and the ILA pass count.

### How I set up the ILA triggers

I connected a 32-bit probe to the MIG user clock domain. Bit 31 shows calibration status. I use bits 30:28 to distinguish a completed pass (5) from a failure (6). On failure, bits 27:24 hold the beat index and bits 23:16 show the pass counter modulo 256. The lower 16 bits expose the AXI handshakes and responses. The test overwrites the first 1 KiB of DDR3 on every pass.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
