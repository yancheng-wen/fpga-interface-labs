# fpga-sgmii-lab

## SGMII 千兆串行通信

在 V7 摄像头工程里，图像接收和网口回传分属两条链路。我把图像负载换成带序号的 UDP 包，单独观察数据能否从 FPGA 走到电脑，再原路返回。

### 硬件

xc7vx690tffg1761-2 · constraints/top.xdc

我沿第 11 页的 88E1111 追到第 7 页的收发器，再看第 6 页的复位。先核对串行对的方向和参考时钟，再核对 PHY 的模式绑带。本例依赖板上 PHY 以 SGMII 模式启动，不写 MDIO。

GT V8/V7 提供 125 MHz，AU38 差分系统时钟为 200 MHz。PCS/PMA 选 SGMII，打开带内协商，使用内置共享逻辑。测试端固定千兆全双工，低速模式需要另外处理时钟使能。

我先释放 AL19 上的 PHY 复位，再释放 PCS。复位完成、隔离解除且链路有效后，udp_probe 发出 32 字节负载。前四字节是大端序号，后面依次为 0 到 27。回包时先看 FCS，再把序号和发送记录配对。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真从 GMII 字节端口注入 ARP、正常回包和错误 FCS。对照发送使能、接收有效及正确帧计数，确认损坏的帧没有混入正常回包。这里没有模拟收发器或网线。

WNS +2.214 ns · WHS +0.044 ns · LUT / FF / BRAM 2031 / 3491 / 4 · DRC CFGBVS-1, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 更换板卡时务必按配置电压设置 CFGBVS 和 CONFIG_VOLTAGE。

我用专用网卡直连。电脑配置为 192.168.10.1/24、MAC 02:00:00:00:00:01，板端为 192.168.10.2、MAC 02:00:00:00:00:02。添加板端静态邻居后运行 python host.py。电脑从 UDP 5001 回送到板端 5000，脚本检查 100 个连续包。电脑收到包而板端计数不变时，我先检查回程的 MAC 和防火墙。

ILA probe0 · [63:48] PCS status · [47:32] good · [31:16] bad · [15:8] echo[7:0] · [7:0] TX[7:0]

[调试笔记](https://yancheng-wen.github.io/projects/sgmii-lab.html)

## Gigabit Ethernet over SGMII

In my Virtex-7 camera design, image capture and network transport use separate paths. I replaced the pixels with numbered UDP packets so I could track a round trip to the PC.

### Hardware

xc7vx690tffg1761-2 · constraints/top.xdc

I followed the 88E1111 on sheet 11 to the transceiver on sheet 7 and the reset line on sheet 6. Check pair direction, reference clock and PHY straps. The PHY must boot in SGMII mode. This design performs no MDIO writes.

V8/V7 supply the 125 MHz GT reference. The differential system input at AU38 runs at 200 MHz. I selected SGMII with in-band negotiation and internal shared logic. This test uses gigabit full duplex. Lower rates require clock-enable handling.

I release PHY reset on AL19 before the PCS. Once reset is complete, isolation clears and the link is up, udp_probe sends 32 bytes. The first four carry a big-endian sequence number followed by bytes 0 through 27. I check the FCS and match the returned sequence.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The testbench drives ARP, a valid echo and a corrupted FCS at the GMII boundary. Compare TX enable, RX valid and the good-frame count. A bad frame must not count as an echo. The transceiver and cable are outside this test.

WNS +2.214 ns · WHS +0.044 ns · LUT / FF / BRAM 2031 / 3491 / 4 · DRC CFGBVS-1, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Set CFGBVS and CONFIG_VOLTAGE for the target board.

Use a dedicated NIC at 192.168.10.1/24 with MAC 02:00:00:00:00:01. The board uses 192.168.10.2 and 02:00:00:00:00:02. Add a static neighbor for the board and run python host.py. The PC echoes 100 consecutive packets from UDP 5001 to board port 5000. If only the PC receives traffic, check the return MAC and firewall first.

ILA probe0 · [63:48] PCS status · [47:32] good · [31:16] bad · [15:8] echo[7:0] · [7:0] TX[7:0]

[Notes](https://yancheng-wen.github.io/en/projects/sgmii-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
