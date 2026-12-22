# 23-arp-icmp

## FPGA 以太网 ARP 与 ICMP

我用一次地址解析和一次 Ping 检查网口收发。先让电脑找到板卡的 MAC 地址，再检查板卡能否原样返回请求中的数据。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

原理图第 5 页的 KSZ9031 完成物理层收发，第 12 页可核对连接器。F15 接收 125 MHz RXC，四位数据在两个边沿传输。先看 PHY 复位释放，再看 RXC 是否连续。

沿用千兆板卡的 IDDR、ODDR 和 30 档输入延时，PLL 产生 200 MHz 校准参考。F15 使用非专用时钟路由，换板需重新核对管脚、PHY 内部延时和实际采样窗口。

echo_peer 从 0xD5 后开始按字节计数，先验证以太网 FCS。ARP 按双方地址生成应答。Ping 分支只接收固定对端、无选项且未分片、数据区 32 字节的 IPv4 请求。交换地址后 IP 首部和不变，ICMP 类型变化需更新校验和，发送时重算 FCS。一次只处理一个请求。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

逐字节核对 72 字节 ARP 和 86 字节 Echo 回复，长度包含前导码、帧起始符和 FCS。第三次请求改动载荷后只重算 FCS，ICMP 校验失败，拒绝数增至 1，发送端保持空闲。

WNS +2.874 ns · WHS +0.053 ns · LUT / FF / BRAM 1709 / 2797 / 4 · DRC PLCK-12, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

用独立网卡直连，主机设 192.168.10.1/24、MAC 02:00:00:00:00:01，板卡为 192.168.10.2、MAC 02:00:00:00:00:02。Windows 执行 ping -4 -l 32 192.168.10.2。若 ARP 计数不动，先检查缓存和网卡地址。图中为仿真，ILA 可按下列位段观察计数低八位。

ILA probe0 · [63:56] Echo · [55:48] rejected · [47:40] ARP · [39:32] replies · [31:28] reset_n TX_EN RX_DV RX_ER · [27:20] RX

[调试笔记](https://yancheng-wen.github.io/projects/arp-icmp-lab.html)

## Ethernet ARP and ICMP on FPGA

I use address resolution and a ping to test both directions. The PC learns the board MAC address before asking the board to echo a payload.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Sheet 5 shows the KSZ9031 PHY and sheet 12 the connector. F15 receives 125 MHz RXC. Four data bits on each edge form one byte. Check PHY reset release and a continuous receive clock first.

The carrier uses IDDR, ODDR and 30 input delay taps with a 200 MHz PLL reference. F15 uses non-dedicated clock routing. Recheck pin placement, PHY delays and sampling margin on another board.

echo_peer counts bytes after 0xD5 and checks FCS. ARP constructs an address reply. Echo accepts one fixed peer with 32 payload bytes, no options or fragmentation. Swapping addresses preserves the IP header sum. Changing ICMP type requires a checksum update and transmission generates a fresh FCS. Only one request is handled at a time.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The test checks all 72 ARP and 86 echo reply bytes including preamble, delimiter and FCS. The third request changes payload and regenerates only FCS. The ICMP checksum fails, the reject count reaches one and TX stays idle.

WNS +2.874 ns · WHS +0.053 ns · LUT / FF / BRAM 1709 / 2797 / 4 · DRC PLCK-12, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Use a dedicated direct link. Set the PC to 192.168.10.1/24 and 02:00:00:00:00:01. The board uses 192.168.10.2 and 02:00:00:00:00:02. On Windows run ping -4 -l 32 192.168.10.2. Check the neighbor cache and NIC address if ARP stays flat. The plot is simulation. ILA shows low counter bytes.

ILA probe0 · [63:56] Echo · [55:48] rejected · [47:40] ARP · [39:32] replies · [31:28] reset_n TX_EN RX_DV RX_ER · [27:20] RX

[Notes](https://yancheng-wen.github.io/en/projects/arp-icmp-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.
