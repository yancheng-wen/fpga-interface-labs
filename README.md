# 万兆以太网 UDP / 10 Gigabit Ethernet UDP

Vivado 2019.2 · xc7vx690tffg1157-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/udp10g-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/udp10g-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +0.249 ns · WHS +0.050 ns · LUT / FF / BRAM 6672 / 8096 / 9 · DRC RTSTAT-10

已生成 top.bit 和 top.ltx。Vivado 对 MAC 和 PCS/PMA 提示评估许可警告，功能可能限时，未连接硬件复测。Bitstream and probes generated with MAC and PCS/PMA evaluation warning 12-1790. Operation may be time-limited. No live board retest.

AXI 10 Gigabit Ethernet 3.1 (BASE-R, AXI-Lite), AXI4-Stream Data FIFO 2.0 (TX/RX, packet mode, 512 × 64), ILA 6.2. Run python scripts/check_udp.py after simulation.

Linux 静态邻居示例，替换 IFACE 为专用测试网卡。Linux example for the isolated test NIC only.

    sudo ip neigh replace 192.168.10.2 lladdr 02:00:00:00:00:02 nud permanent dev IFACE

不使用 VLAN、IP 选项或分片。Use untagged, unfragmented IPv4 without options. Compare the ILA count before and after host.py (+100, modulo counter width).

## 万兆以太网 UDP

万兆光口调试时，我把“链路能锁定”和“主机能收到正确的数据”分开检查。从参考时钟、PCS 块锁定，到帧末的字节掩码和回包序号，每一步都有对应的观察点。

原板联调时，接收端的字节顺序直接影响命令解析。64 位总线上的低字节先到，不能把每拍的八个字节整体倒序。我用固定载荷核对地址和端口，再用返回的序号确认接收方向。

**上板条件**  需要匹配的 Virtex-7 光口板、156.25 MHz 参考和具备比特流生成权限的 10G IP。保留 AXI-Lite 管理和收发 FIFO，使用固定格式 UDP 收发代替原工程的 uiudp_stack.dcp，不包含采集命令和 DDR 读出。

### 从主机收包到 FPGA 回包计数

使用专用网卡直连，主机设为 192.168.10.1/24、MAC 02:00:00:00:00:01。板端固定 192.168.10.2、MAC 02:00:00:00:00:02。先为板端设置静态邻居项，再运行 python host.py。脚本检查来自 UDP 5000 的 100 个连续序号，并从 5001 原样回发载荷。主机收满后，还要在 ILA 对照回包计数。

probe0[63] 是同步后的块锁定，[62] 是接收 FIFO 溢出记录，[60] 为回包匹配脉冲，[59:44] 为累计匹配数，[43:32] 为回包序号低 12 位。发送侧看 [22:20] 同时为高时 [19:12] 是否等于 0x03。

## 10 Gigabit Ethernet UDP

For the 10GbE card I check PCS block lock separately from host reception. I trace the reference clock, byte enables on the last beat and the sequence in the returned payload.

On the original card the receive byte order affected command parsing. Byte lane zero arrives first. Reversing each eight-byte word corrupts the fields. I check addresses and ports against a known payload, then inspect the returned sequence.

**Hardware**  Requires the matching Virtex-7 SFP+ board, 156.25 MHz reference and 10G IP licensed for bitstream generation. AXI-Lite and both packet FIFOs are included. Fixed UDP probes replace uiudp_stack.dcp and omit acquisition commands and DDR readout.

### Checking both directions

Connect a dedicated NIC directly. Use 192.168.10.1/24 and MAC 02:00:00:00:00:01 on the PC. Add a static neighbor for 192.168.10.2 at 02:00:00:00:00:02. Run python host.py. It checks 100 consecutive datagrams from UDP port 5000 and returns the payload from port 5001. Check the return count in the ILA as well.

probe0[63] shows synchronized block lock, [62] flags RX FIFO overflow, [60] pulses on a match, [59:44] counts matches and [43:32] holds the low 12 sequence bits. Check [19:12] for 0x03 when [22:20] is 111.

## 光口锁定后怎样核对一帧数据

1. 我先检查板上的 200 MHz 差分输入与 LMK 输出。配置完成后逻辑留出约 20 ms，再释放 PHY 复位。若 [63] 持续为低，先核对 156.25 MHz 参考、光模块、光纤收发方向和对端速率。

2. 对照主机抓包时，用 udp.dstport == 5001 过滤。MAC 前一帧是 14 + 20 + 8 + 32 = 74 字节。数九个完整拍和最后两个字节。抓包工具常不显示 FCS，不要把缺少的 4 字节误判成丢包。

3. 先记录回包计数，再启动 host.py。主机通过且计数增加 100 才能同时核对两个方向。若 [62] 置位，接收 FIFO 曾无法接收数据，先复位并降低源端负载再定位。约 1 ms 的发包间隔用于查字段，不能据此推算万兆吞吐量。

## Checking a frame after optical lock

1. I check the 200 MHz differential input and LMK outputs first. The design allows about 20 ms after configuration before releasing PHY reset. If bit 63 remains low, check the 156.25 MHz reference, optics, fiber direction and peer rate.

2. Filter on udp.dstport == 5001. Before the MAC, 14 + 20 + 8 + 32 gives 74 bytes, or nine full beats and two final bytes. Capture tools often omit the FCS. Do not count that as a truncated payload.

3. Record the reply count before running host.py. Check for a host pass and a delta of 100. Bit 62 latches an RX FIFO overrun. Reset and reduce offered load before repeating. The roughly 1 ms gap is for field inspection, not throughput measurement.

## 工程文件 / Source map

- RTL — ad9625_spi_master.v · echo_check.v · lmk_clock_control.v · top.v · udp_source.v
- IP — axis_data_fifo_0.xci · monitor.xci · net10.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
