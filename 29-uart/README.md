# UART · 字节回环与奇偶校验 · UART · Loopback and Parity

我用一条接收线和一条发送线检查异步串行通信。双方约定波特率和帧格式，接收端从起始位下降沿恢复采样位置。我先把收发器在仿真中接成回环，再对照板上接收、缓存和发送的先后顺序。

I use separate RX and TX lines to test asynchronous serial communication. Both endpoints agree on baud rate and framing. The falling start edge anchors sampling. I compare simulation loopback with the sequence of receive, buffer and transmit events on the board.

## Vivado 2019.2 · xc7a35tfgg484-2 / uart_test

来源 / Source · uart_study

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl

Run behavioral simulation from sim_1 using Run All.


capture.csv 为原始 ILA 文件中所选信号的完整采样窗口。Selected signals from the original ILA capture, before revisions.

200 MHz differential clock on R4, active-low reset on F15, RX L14 and TX L15. 115200 bit/s, odd parity, two TX stop bits. Use isolated bytes with a gap. The testbench checks odd and even parity at module level. The released RTL corrects sampling and even parity. Original ALINX notice retained in rtl/uart_test.v.

Historical routed WNS / WHS (ns) · .678 / .056 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.

## 错误帧能被丢弃吗？

在 sim/tb.v 中，接收线为 tx 与 corrupt 的异或。把起始位编号为 0，依次翻转第 9 位（分别测试奇、偶校验），再单独拉低第 10 位。每次只改变一个完整位周期，发送器内部数据保持不变。

在 200 MHz、115200 bit/s 下，每位为 1736 拍。XSim 中四帧正常数据均通过，三帧损坏数据均未引起 valid 脉冲，随后再次发送 0x34 接收成功。最后计数为 5。这个测试覆盖收发模块间的回环，不包含 USB 串口桥。

板上复现时，串口助手选择 115200、8 位数据、奇校验、2 位停止位（8O2），关闭本地回显和自动换行，按十六进制单发 34。切换到偶校验再发相同字节，板端仍保持奇校验，预期没有回送。切回 8O2 再发一次，检查回送是否恢复。不要用文本模式发送字符串“34”，它会产生两个字节。

## Does the receiver reject damaged frames?

In sim/tb.v the receiver sees tx XOR corrupt. Counting start as cell 0, invert cell 9 for odd and even parity in separate trials. Then pull cell 10 low for a full bit. The transmitter continues sending the original byte.

At 200 MHz and 115200 bit/s the divider uses 1,736 clocks per bit. XSim accepted four clean frames and suppressed valid on all three damaged frames. A clean 0x34 then raised the accepted count to five. This is module loopback without the USB bridge.

For a board check select 115200, eight data bits, odd parity and two stop bits (8O2). Disable local echo and line endings. Send one hex byte 34. Change only the terminal to even parity and repeat. Expect no echo. Return to 8O2 and check for recovery. In text mode the string “34” sends two bytes.
