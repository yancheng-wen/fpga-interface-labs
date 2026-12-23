# Artix-7 · 隔离板内 AXI 主机 · Artix-7 · Isolate the local master

这一版把 PCIe 通路移出测试范围。先用 VIO 发起请求，在没有另一主机竞争时观察 S0_AXI 与 MIG 的握手，再回到 K7 比较互连和跨时钟引入的等待。A7 与 K7 使用各自的 XDC、时钟和 MIG 参数，不能互换。

This build isolates the local master from PCIe. Issue a request with VIO and inspect S0_AXI and MIG handshakes before comparing interconnect and clock-crossing stalls on K7. Use the XDC, clocks and MIG settings for the selected board.

## Vivado 2019.2 · xc7a35tfgg484 / top_all

来源 / Source · test111/A7_axiddr3_test

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl

Run behavioral simulation from sim_1 using Run All.


Historical routed WNS / WHS (ns) · .960 / .036 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
