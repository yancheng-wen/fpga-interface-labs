# fpga-rs485-lab

## RS485 半双工通信

在混合通信板上，串口字节正确只是第一步。我还要检查最后一位发完之前驱动有没有提前关闭，以及下一次接收前总线是否已释放。

### 硬件

xc7k325tffg900-2 · constraints/top.xdc

第 5 页的收发器把 FPGA 逻辑电平转换到差分总线，第 11 页是板间连接。我用 P23 接收、K28 发送，K29 控制驱动，N24 控制低有效接收使能。接线前核对极性、参考地和两端终端电阻。

100 MHz 除以 115,200 得到约 868.06，每位使用 868 拍。输入通过两级寄存器同步。ILA 以 100 MHz 采样，深度 32,768 点，窗口约 327.68 µs，可覆盖一次单字节请求与回显。

serial_echo 在起始位中点复核低电平，之后每隔一位采样一次，低位先收。停止位正确才应答。先等一位让对端释放，再拉高 DE 和接收禁止信号，提前一位打开驱动。完整停止位结束才撤销 DE。

### 复现与调试

在 Vivado 2019.2 命令行中进入解压后的短英文路径，先仿真，再从空工程目录构建。只创建工程时可单独运行 create.tcl。

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

仿真送入 0x96，逐位比较回显并检查驱动窗口。第二帧把 0x3A 的停止位故意拉低，检查错误计数增加且没有回显。每 20 拍记录一次图中的三个信号。

WNS +5.968 ns · WHS +0.044 ns · LUT / FF / BRAM 1114 / 1901 / 13 · DRC RTSTAT-10

下表来自独立工程，含在线调试核。裕量只覆盖已约束的内部路径，仍需按目标板检查外部建立和保持时间。

原板模块联调记录中，FIFO 数据端为 0xAB。独立工程专门观察单字节换向。电脑以 115200、8N1 发送一个字节，收到回显后再发下一个。不要连续灌入多字节报文，回显期间接收器处于关闭状态。

ILA probe0 · [12] RX · [11] TX · [10] DE · [9] valid · [8] error · [7:0] byte

[调试笔记](https://yancheng-wen.github.io/projects/rs485-lab.html)

## Half-Duplex RS-485

On the mixed I/O board I check more than the UART byte. I look for early driver shutdown at the final bit and verify that the bus is free before the next request.

### Hardware

xc7k325tffg900-2 · constraints/top.xdc

Sheet 5 shows the transceiver and sheet 11 the board connector. P23 receives, K28 transmits, K29 enables the driver and N24 controls active-low receive enable. Check pair polarity, reference ground and termination at both ends.

At 100 MHz, 115,200 bit/s requires about 868.06 clocks per bit. I use 868 and synchronize RX through two registers. The 32,768-sample ILA window spans 327.68 µs, enough for a one-byte request and echo.

serial_echo confirms the start bit at its midpoint and samples subsequent bits LSB first. A valid stop allows a reply. I wait one bit for the peer to release the line, then assert DE and disable reception for one bit before transmission. DE falls after the full stop bit.

### Build and debug

Use a short ASCII path in the Vivado 2019.2 command prompt. Simulate first and build with no existing project folder. For project creation only, run create.tcl separately.

~~~sh
vivado -mode batch -source scripts/simulate.tcl
vivado -mode batch -source scripts/build.tcl
~~~

The checker sends 0x96 and compares the echo bit by bit while checking the driver window. A low stop bit on 0x3A must produce a framing error without a reply. The plot samples every 20 cycles.

WNS +5.968 ns · WHS +0.044 ns · LUT / FF / BRAM 1114 / 1901 / 13 · DRC RTSTAT-10

These figures include the debug cores. Slack covers constrained internal paths. Check external setup and hold times on the target board.

The original module trace shows 0xAB at the FIFO data port. The standalone design isolates single-byte turnaround. Send one byte at 115200 8N1 and wait for the echo before sending another. The receiver is disabled while transmitting.

ILA probe0 · [12] RX · [11] TX · [10] DE · [9] valid · [8] error · [7:0] byte

[Notes](https://yancheng-wen.github.io/en/projects/rs485-lab.html)

## IP and license

The MIT license covers original RTL, tests, scripts and documentation. AMD/Xilinx IP is subject to its own terms. The XCI files document the IP configurations recreated by scripts/create.tcl. No generated vendor HDL is bundled.
