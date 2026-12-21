# RGMII/GMII 千兆通信 / RGMII/GMII Gigabit Ethernet

Vivado 2019.2 · xc7k325tffg900-2 · rtl/top.v · constraints/top.xdc

[调试笔记](https://yancheng-wen.github.io/projects/rgmii-lab.html) · [Debugging notes](https://yancheng-wen.github.io/en/projects/rgmii-lab.html)

## 从源码构建 / Build from source

仅在器件、时钟、外设和接线方式兼容时，才可只改引脚约束。先核对板上电压和外部时序。解压到短英文路径，按下方板卡条件修改 XDC。在目录根部执行以下命令。build.tcl 已调用 create.tcl，请勿重复创建工程。

Check device, bank voltage, peripheral wiring, clocking and external timing before programming. Adjust the XDC for compatible hardware. Run from a fresh short ASCII path. The build creates the project and regenerates IP locally.

    vivado -mode batch -source scripts/simulate.tcl
    vivado -mode batch -source scripts/build.tcl

用 Hardware Manager 加载同一次构建的 CODEX/top.bit 和 CODEX/top.ltx。行为仿真只检查测试台覆盖的逻辑。Use matching bitstream and probes in Hardware Manager. Simulation covers the testbench logic only.

WNS +3.582 ns · WHS +0.044 ns · LUT / FF / BRAM 1335 / 2243 / 4 · DRC PLCK-12, RTSTAT-10

本次生成 top.bit 和 top.ltx，未连接硬件复测。Bitstream and probes built. No live board retest.

Linux 静态邻居示例，替换 IFACE 为专用测试网卡。Linux example for the isolated test NIC only.

    sudo ip neigh replace 192.168.10.2 lladdr 02:00:00:00:00:02 nud permanent dev IFACE

不使用 VLAN、IP 选项或分片。Use untagged, unfragmented IPv4 without options. Compare the ILA count before and after host.py (+100, modulo counter width).

## RGMII/GMII 千兆通信

千兆采集卡的网口能亮灯，接收的数据仍可能出错。我从 PHY 的随路时钟开始，依次核对半字节顺序、控制信号和整帧校验，最后用电脑回包检查反向通路。

观察 RX_CTL 时要对照两个边沿。上升沿是数据有效，下降沿是有效与错误的异或。若字节顺序正确但整帧校验失败，还要检查 PHY 是否已经加过时钟延时，避免板上延时和 FPGA 延时叠加。

**上板条件**  仅用于千兆全双工直连，使用 125 MHz RXC。保留原板 30 档接收延时和 F15 非专用时钟路由。移植时核对 PHY 延时和 RXC 管脚。固定 UDP 探测不包含 ARP、ICMP 或原采集命令。

### 从主机收包到 FPGA 回包计数

使用专用网卡直连，主机设为 192.168.10.1/24、MAC 02:00:00:00:00:01。板端固定 192.168.10.2、MAC 02:00:00:00:00:02。先为板端设置静态邻居项，再运行 python host.py。脚本检查来自 UDP 5000 的 100 个连续序号，并从 5001 原样回发载荷。主机收满后，还要在 ILA 对照回包计数。

probe0[63:56]、[55:48] 分别是匹配帧和未通过检查的帧计数低 8 位，[47:40]、[39:32] 分别是发送序号和回包序号低 8 位。用 [29] 触发 RX_DV，对照 [28] 的 RX_ER 和 [27:20] 的接收字节。

## RGMII/GMII Gigabit Ethernet

A PHY link light cannot establish data integrity. I check the forwarded clock, nibble order, control signals and frame check sequence, then use a host reply to exercise the reverse path.

Read RX_CTL on both edges. The rising edge carries valid and the falling edge carries valid XOR error. If nibble order is correct but FCS fails, check whether the PHY and FPGA both add delay.

**Hardware**  Use a dedicated full-duplex gigabit link with 125 MHz RXC. Check the original 30 input taps and non-dedicated F15 clock route against your PHY and pinout. This fixed UDP probe excludes ARP, ICMP and acquisition commands.

### Checking both directions

Connect a dedicated NIC directly. Use 192.168.10.1/24 and MAC 02:00:00:00:00:01 on the PC. Add a static neighbor for 192.168.10.2 at 02:00:00:00:00:02. Run python host.py. It checks 100 consecutive datagrams from UDP port 5000 and returns the payload from port 5001. Check the return count in the ILA as well.

probe0[63:56] and [55:48] show the low bytes of accepted and rejected counts. [47:40] and [39:32] show the low bytes of the transmit and returned sequences. Trigger on RX_DV [29] and inspect RX_ER [28] and RX data [27:20].

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
