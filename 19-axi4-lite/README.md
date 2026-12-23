# 19-axi4-lite

## AXI4-Lite 寄存器读写

我把上位机修改采集参数的操作拆成地址、数据和响应，观察地址与数据先后到达时寄存器怎样更新。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

原理图第 3 页的 Y1 通过 T26 提供系统时钟。这里用板内时序发生器代替主机下发命令，五条通道均在 FPGA 内部，无需引出到连接器。

我用 32 位地址和数据、4 位 WSTRB，每位对应一个字节。读写各保留一笔未完成事务，足以观察响应被阻塞时的数据保持。ILA 与寄存器共用 100 MHz 时钟。

0x00 对应控制字，0x04 对应周期。两个暂存槽分别接收 AW 和 W，收齐才按掩码提交一次。写响应未被接收前停止接收下一笔写入。访问 0x08 返回 SLVERR，读数据为零。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

每 16 拍安排一次写回读。先送地址再送数据，下一轮交换顺序并把 WSTRB 改为 0101，只更新字节 0 和 2。波形中 BVALID 保持到第 7 拍应答。自检比较回读值，并核对非法地址响应。

WNS +5.151 ns · WHS +0.060 ns · LUT / FF / BRAM 1235 / 2161 / 4 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。 下载前请按板上配置电压核对 CFGBVS 和 CONFIG_VOLTAGE，并复核报告列出的 DRC 警告。

用 AW 或 W 上升沿触发，先看两者是否都到达，再检查 BVALID 是否保持到 BREADY。观察 RVALID 期间的数据，预期错误响应为二进制 10。最高位记录非预期错误。

ILA probe0 · [63] error · [62:56] AWVALID WVALID BVALID BREADY ARVALID RVALID RREADY · [55:52] BRESP RRESP · [51:48] WSTRB · [47:32] count · [31:0] RDATA

[调试笔记](https://yancheng-wen.github.io/projects/axi4-lite-lab.html)

## AXI4-Lite Register Access

I trace a host configuration write from address and payload to response, including cases where data arrives first.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Y1 on sheet 3 supplies the system clock through T26. An internal sequencer stands in for a host. All five channels stay inside the FPGA.

The design uses 32-bit addresses and data. Each of four WSTRB bits enables one byte. One outstanding transaction per direction makes stalls visible. Registers and ILA share the 100 MHz clock.

Control is at 0x00 and period at 0x04. Separate slots collect AW and W. Once both are occupied the enabled bytes commit once. A pending response blocks new writes. Address 0x08 returns SLVERR and reads as zero.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

Each 16-cycle sequence writes and reads back. The second sequence reverses AW and W and uses 0101 to update bytes 0 and 2. BVALID stays asserted until step 7. The test checks readback and invalid-address responses.

WNS +5.151 ns · WHS +0.060 ns · LUT / FF / BRAM 1235 / 2161 / 4 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board. Verify CFGBVS and CONFIG_VOLTAGE against the board and review the DRC warnings below.

Trigger on AW or W, check that both arrive and that BVALID persists until BREADY. Inspect data during RVALID. The expected error response is binary 10. The top bit latches unexpected errors.

ILA probe0 · [63] error · [62:56] AWVALID WVALID BVALID BREADY ARVALID RVALID RREADY · [55:52] BRESP RRESP · [51:48] WSTRB · [47:32] count · [31:0] RDATA

[Notes](https://yancheng-wen.github.io/en/projects/axi4-lite-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.


### [AXI-Lite · 从地址窗口到寄存器 / AXI-Lite · From window to registers](./k7-bram/)

主机请求经过 XDMA 的 M_AXI_LITE 和 AXI BRAM Controller，转换成 bram_en、bram_we、地址与数据。控制窗口基址为 0xC0000000，大小 8 KiB。若驱动提供相对窗口的访问接口，传寄存器偏移即可。
