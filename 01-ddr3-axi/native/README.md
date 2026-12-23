# MIG 原生端口 · 分开看命令与数据 · MIG Native · Commands and data

这份 K7 工程使用 32 位 DDR3、4∶1 时钟比和 256 位用户数据。top 直接例化 MIG。mem_test 产生重复字节测试码，mem_burst 负责把突发请求拆到 app 接口。它与前文 64 位 DDR3 的 AXI 版本使用不同的板级连接。

This K7 design uses a 32-bit DDR3 bus, a 4:1 ratio and a 256-bit user port. The top instantiates MIG directly. mem_test generates repeated byte patterns and mem_burst sequences native app transactions. Its wiring differs from the 64-bit AXI example.

我分别统计 app_en 与 app_rdy 同时有效的命令、app_wdf_wren 与 app_wdf_rdy 同时有效的写数据。读回只在 app_rd_data_valid 时比较。原始 4096 点记录中，校准始终有效，读数据有效 1740 拍，写数据请求 1717 拍，error_OBUF 没有拉高。窗口截取了部分突发，两个计数无需相等。

I count accepted commands and accepted write data independently, then compare only valid read beats. In the original 4,096 samples, calibration stays high throughout. There are 1,740 valid read cycles and 1,717 write request cycles with no asserted error_OBUF. The capture cuts through bursts, so the counts need not match.

## Vivado 2019.2 · xc7k325tffg900 / top

来源 / Source · test111/ddr3_study

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



capture.csv 为原始 ILA 文件中所选信号的完整采样窗口。Selected signals from the original ILA capture, before revisions.

Historical routed WNS / WHS (ns) · .182 / .056 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
