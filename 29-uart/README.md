# UART · 字节回环与奇偶校验 · UART · Loopback and Parity

我用一条接收线和一条发送线检查异步串行通信。双方约定波特率和帧格式，接收端从起始位下降沿恢复采样位置。我先把收发器在仿真中接成回环，再对照板上接收、缓存和发送的先后顺序。

I use separate RX and TX lines to test asynchronous serial communication. Both endpoints agree on baud rate and framing. The falling start edge anchors sampling. I compare simulation loopback with the sequence of receive, buffer and transmit events on the board.

## Vivado 2019.2 · xc7a35tfgg484 / uart_test

来源 / Source · uart_study

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl

Run behavioral simulation from sim_1 using Run All.


capture.csv 为原始 ILA 文件中所选信号的完整采样窗口。Selected signals from the original ILA capture, before revisions.

200 MHz differential clock on R4, active-low reset on F15, RX L14 and TX L15. 115200 bit/s, odd parity, two TX stop bits. Use isolated bytes with a gap. The testbench checks odd and even parity at module level. The released RTL corrects sampling and even parity. Original ALINX notice retained in rtl/uart_test.v.

Historical routed WNS / WHS (ns) · .678 / .056 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
