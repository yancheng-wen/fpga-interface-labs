# RGMII/GMII 千兆通信 / RGMII/GMII Gigabit Ethernet

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/rgmii-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/rgmii-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +3.660 ns · WHS +0.058 ns · LUT / FF / BRAM 1394 / 2249 / 4 · DRC PLCK-12, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

不使用 VLAN、IP 选项或分片。Use untagged, unfragmented IPv4 without options. Compare the ILA count before and after host.py (+100, modulo counter width).

## RGMII/GMII 千兆通信

千兆采集卡的网口能亮灯，接收的数据仍可能出错。我从 PHY 的随路时钟开始，依次核对半字节顺序、控制信号和整帧校验，最后用电脑回包检查反向通路。

观察 RX_CTL 时要对照两个边沿。上升沿是数据有效，下降沿是有效与错误的异或。若字节顺序正确但整帧校验失败，还要检查 PHY 是否已经加过时钟延时，避免板上延时和 FPGA 延时叠加。

**上板条件**  仅用于千兆全双工直连，使用 125 MHz RXC。保留原板 30 档接收延时和 F15 非专用时钟路由。移植时核对 PHY 延时和 RXC 管脚。支持固定对端 ARP 应答和 UDP 收发，不含 ICMP 或采集命令。

### 从主机收包到 FPGA 回包计数

使用专用网卡直连，主机设为 192.168.10.1/24、MAC 02:00:00:00:00:01。板端固定 192.168.10.2、MAC 02:00:00:00:00:02。运行 python host.py，主机可通过 ARP 解析板端地址。脚本检查来自 UDP 5000 的 100 个连续序号，并从 5001 原样回发载荷。主机收满后，还要在 ILA 对照回包计数。

probe0[63:56]、[55:48] 分别是匹配帧和未通过检查的帧计数低 8 位，[47:40]、[39:32] 分别是发送序号和回包序号低 8 位。用 [29] 触发 RX_DV，对照 [28] 的 RX_ER 和 [27:20] 的接收字节。

## RGMII/GMII Gigabit Ethernet

A PHY link light cannot establish data integrity. I check the forwarded clock, nibble order, control signals and frame check sequence, then use a host reply to exercise the reverse path.

Read RX_CTL on both edges. The rising edge carries valid and the falling edge carries valid XOR error. If nibble order is correct but FCS fails, check whether the PHY and FPGA both add delay.

**Hardware**  Use a dedicated full-duplex gigabit link with 125 MHz RXC. Check the original 30 input taps and non-dedicated F15 clock route against your PHY and pinout. The test supports fixed-peer ARP replies and UDP. It omits ICMP and acquisition commands.

### Checking both directions

Connect a dedicated NIC directly. Use 192.168.10.1/24 and MAC 02:00:00:00:00:01 on the PC. The FPGA answers ARP for 192.168.10.2 at 02:00:00:00:00:02. Run python host.py. It checks 100 consecutive datagrams from UDP port 5000 and returns the payload from port 5001. Check the return count in the ILA as well.

probe0[63:56] and [55:48] show the low bytes of accepted and rejected counts. [47:40] and [39:32] show the low bytes of the transmit and returned sequences. Trigger on RX_DV [29] and inspect RX_ER [28] and RX data [27:20].

## 从 ARP 请求到 UDP 回包

1. 我先把专用网卡设成前文指定的 IP 和 MAC，确认协商到千兆全双工。抓包过滤 arp or udp.port == 5001。若邻居缓存已有记录，系统可能直接发送 UDP。需要单独检查 ARP 时，可从该网卡对 192.168.10.2 发 arping 请求。

2. arp_peer.v 匹配固定主机的地址与查询目标。接收端检查帧长和 FCS 后才排队应答。应答含 42 字节头部和 18 字节补齐，加上前导码、帧起始符和 FCS，GMII 上共 72 字节。应答不占用 UDP 序号。

3. 仿真逐字节检查广播请求对应的应答。上板时先看 ARP 应答的源 MAC，再看 5000 → 5001 的序号及反向回包计数。拒收计数也会记录无关帧，不能直接当作链路误码数。该工程没有 ICMP，应使用 UDP 回包判断收发。

## From ARP to a UDP reply

1. Set the dedicated NIC to the IP and MAC listed above and check for full-duplex gigabit operation. Filter on arp 

2. arp_peer.v matches the fixed peer and target. Frame length and FCS gate the reply. Its 42 header bytes and 18 padding bytes become 72 GMII bytes with preamble, SFD and FCS. ARP leaves the UDP sequence unchanged.

3. Simulation checks the response to a broadcast request byte by byte. On hardware inspect the ARP source MAC, the sequence from 5000 to 5001 and the reverse count. Rejections include unrelated traffic. Use UDP replies rather than ping because ICMP is absent.

## 工程文件 / Source map

- RTL — arp_peer.v · gmii_bridge.v · top.v · udp_probe.v
- IP — monitor.xci

ip/ 下按模块保存 Vivado 2019.2 的顶层 XCI 供检查或单独导入。默认构建由 Tcl 重建同名 IP，请勿重复添加。子核由 Vivado 生成。外设引脚在 constraints/top.xdc，片内原语在 rtl/top.v 中实例化。

The ip/ directory contains top-level XCI configurations for inspection or separate import. The build recreates the IP from Tcl, including generated subcores. Do not add duplicate instances.

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
