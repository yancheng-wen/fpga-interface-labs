# 24-gbe-udp

## FPGA 千兆 UDP 协议栈

我从一帧 32 字节的测试载荷出发，依次核对封装、回包、序号和各层校验，区分丢包与报文格式错误。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

从原理图第 5 页 PHY 追到第 12 页板间连接器。RXC 的两个边沿拼成一个接收字节，控制线同时恢复有效和错误位。发送方向把每字节拆成两个半字节。

借用第 04 篇的 RGMII 前端，接收延时为 30 档，收发共用 125 MHz RXC。F15 采用非专用时钟路由。本篇把观察点移到帧内偏移和校验逻辑，增加 IPv4 首部校验。

从目的 MAC 算起，第 14 字节开始是 IPv4，第 34 字节是 UDP，第 42 字节开始是四字节大端序号和 0 至 27 的递增数据。接收端累加十个首部字并折回进位，检查端口、长度、内容和 CRC 余数。发送端 UDP 校验字段置零，接收端未验证 UDP 校验和，不支持分片重组。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真逐字节比对首帧，然后分别输入正确回包、错误 FCS 和首部校验错误但 FCS 正确的回包。结果为接收 1 帧、拒绝 2 帧。最后插入 ARP 请求，确认应答不消耗 UDP 序号。

WNS +3.694 ns · WHS +0.050 ns · LUT / FF / BRAM 1428 / 2277 / 4 · DRC PLCK-12, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

专用直连网卡设 192.168.10.1/24、02:00:00:00:00:01。板卡使用 192.168.10.2、02:00:00:00:00:02。运行 python host.py，主机在 5001 端口检查来自 5000 的 100 个连续序号并回发。对照 ILA 回包计数，区分主机收到和板端收到。

ILA probe0 · [63:56] good · [55:48] rejected · [47:40] TX sequence · [39:32] echo sequence · [30:28] TX_EN RX_DV RX_ER

[调试笔记](https://yancheng-wen.github.io/projects/gbe-udp-lab.html)

## Gigabit UDP Stack on FPGA

I trace a 32-byte payload through encapsulation and return, separating sequence gaps from malformed frames.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Trace the PHY on sheet 5 to the connector on sheet 12. RXC edges reconstruct one byte plus valid and error. TX splits each byte into two nibbles.

The RGMII front end from note 04 uses 30 input taps and shares 125 MHz RXC between directions. F15 uses non-dedicated routing. This lab adds IPv4 header verification and focuses on byte offsets and checksums.

Counting from destination MAC at zero, IPv4 starts at 14, UDP at 34 and payload at 42. A big-endian sequence precedes bytes 0–27. RX folds ten header words and checks ports, length, pattern and CRC residue. TX uses a zero UDP checksum. RX does not verify UDP checksums or reassemble fragments.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

After comparing the first frame byte by byte, simulation supplies a valid echo, a bad FCS and a bad IP checksum with a valid FCS. One frame passes and two fail. An ARP response leaves the UDP sequence unchanged.

WNS +3.694 ns · WHS +0.050 ns · LUT / FF / BRAM 1428 / 2277 / 4 · DRC PLCK-12, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

On a dedicated link set the NIC to 192.168.10.1/24 and 02:00:00:00:00:01. The board uses 192.168.10.2 and 02:00:00:00:00:02. Run python host.py. Port 5001 checks 100 consecutive sequences from port 5000 and echoes them. Compare ILA counters to verify the return direction.

ILA probe0 · [63:56] good · [55:48] rejected · [47:40] TX sequence · [39:32] echo sequence · [30:28] TX_EN RX_DV RX_ER

[Notes](https://yancheng-wen.github.io/en/projects/gbe-udp-lab.html)

## IP and license

MIT covers the original RTL, tests, scripts and documentation. AMD/Xilinx IP is governed by its own license. Use Vivado 2019.2 with the IP simulation libraries installed.
