# 20-axi4-full

## AXI4 Full 突发读写

我让一段 1 KiB 数据跨过 0x1000，观察控制器如何拆成两次合法突发，再按原顺序读回校验。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

原理图第 6、7 页是 FPGA 侧连接，第 12、13 页的四颗存储器各承担 16 位。外部 64 位总线按 BL8 传输，对应用户侧一拍 512 位。下方只列顶层 XDC，DDR3 的 DQ、DQS、地址和控制管脚由 MIG 工程文件定义。

沿用 DDR3 笔记的 MIG 7 Series 配置，脚本从 ip/mig_b.prj 重建控制器。先核对目标板的存储器型号、速率和引脚。校准完成后才从用户时钟域发起写入。

axi_test 独立跟踪 AW 和 W。只有写握手才递增拍号，最后一拍送 WLAST，等 B 响应成功才切换分段。两段都写完再读。每个 32 位字含段号、轮次、拍号和字位置，读回时同时核对 RRESP 和 RLAST。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真用存储模型插入停顿，检查两段起始地址和边界。第一轮 16 拍全部匹配，第二轮第 3 个读回拍翻转最低位，状态进入 6。图中只标出实际写入、末拍写入和有效读取。

WNS +0.447 ns · WHS +0.054 ns · LUT / FF / BRAM 11679 / 9821 / 2 · DRC REQP-1709, RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

上板会循环覆盖 DDR3 的 0x0F00 至 0x12FF，请使用独立测试环境。先观察校准标志，再数两次 WLAST 前的有效写拍。正常时通过计数持续递增，若停在状态 6，检查响应码和末拍位置。

ILA probe0 · [31] cal · [30:28] state · [27:24] beat · [23:16] passes · [15:7] AWVALID AWREADY WVALID WREADY WLAST BVALID BREADY BRESP · [6:0] ARVALID ARREADY RVALID RREADY RLAST RRESP

[调试笔记](https://yancheng-wen.github.io/projects/axi4-full-lab.html)

## AXI4 Full Burst Transfers

I place a 1 KiB block across 0x1000 and split it into two legal bursts before reading it back in order.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Sheets 6–7 show FPGA connections. Four x16 devices on sheets 12–13 form a 64-bit bus. BL8 yields one 512-bit user beat. The table lists top-level XDC pins. MIG defines memory data, strobes, address and control pins.

The build recreates MIG 7 Series from ip/mig_b.prj using the DDR3 lab settings. Check memory type, speed and pinout on the target board. The test starts in the UI clock domain after calibration.

axi_test tracks AW and W independently. Accepted beats advance the counter. WLAST ends each burst and a successful B response permits the next segment. Both writes precede reads. Each word encodes segment, pass, beat and lane. Readback checks RRESP and RLAST too.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The memory model inserts stalls and checks addresses and boundaries. All sixteen beats match on pass one. Flipping bit zero of the third read beat on pass two trips state 6. The plot shows accepted writes, final writes and valid reads.

WNS +0.447 ns · WHS +0.054 ns · LUT / FF / BRAM 11679 / 9821 / 2 · DRC REQP-1709, RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

This design repeatedly overwrites DDR3 addresses 0x0F00–0x12FF. Use a dedicated test setup. Check calibration and count accepted beats through each WLAST. The pass counter should advance. If state 6 persists inspect responses and last-beat timing.

ILA probe0 · [31] cal · [30:28] state · [27:24] beat · [23:16] passes · [15:7] AWVALID AWREADY WVALID WREADY WLAST BVALID BREADY BRESP · [6:0] ARVALID ARREADY RVALID RREADY RLAST RRESP

[Notes](https://yancheng-wen.github.io/en/projects/axi4-full-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The MIG pin map and memory settings are supplied in ip/mig_b.prj. No generated vendor HDL is bundled.


### [Kintex-7 · 两个主机共享 DDR3 / Kintex-7 · Two masters sharing DDR3](./k7-shared/)

沿图中的 S0_AXI 和 XDMA 两条入口追踪到 MIG。板内 axi_ddr 产生突发，VIO 控制 read_ddr。先让两端使用互不重叠的地址，再停下写端核对同址数据。ILA 里把 ARVALID、ARREADY、RVALID、RREADY 和 RLAST 放在同一个窗口，区分地址已接收和末拍已返回。


### [Artix-7 · 隔离板内 AXI 主机 / Artix-7 · Isolate the local master](./a7-master/)

这一版把 PCIe 通路移出测试范围。先用 VIO 发起请求，在没有另一主机竞争时观察 S0_AXI 与 MIG 的握手，再回到 K7 比较互连和跨时钟引入的等待。A7 与 K7 使用各自的 XDC、时钟和 MIG 参数，不能互换。
