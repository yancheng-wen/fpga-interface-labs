# Kintex-7 · 两个主机共享 DDR3 · Kintex-7 · Two masters sharing DDR3

沿图中的 S0_AXI 和 XDMA 两条入口追踪到 MIG。板内 axi_ddr 产生突发，VIO 控制 read_ddr。先让两端使用互不重叠的地址，再停下写端核对同址数据。ILA 里把 ARVALID、ARREADY、RVALID、RREADY 和 RLAST 放在同一个窗口，区分地址已接收和末拍已返回。

Trace S0_AXI and XDMA to the shared MIG. The local axi_ddr master issues bursts and VIO controls read_ddr. Start with disjoint regions and quiesce writes before comparing the same addresses. Capture ARVALID, ARREADY, RVALID, RREADY and RLAST together to distinguish address acceptance from read completion.

这两个历史板级例程的 AXI 数据宽度为 128 位，AWLEN 为 15，一次传 256 字节。旧版计数器每拍递增，反压时数据会变。修订版只在写握手后推进，最后一拍即使 WREADY 为低也保持 WLAST。定向仿真在每拍前停三拍，逐拍核对数据和末拍标记。

Both board variants transfer 16 beats of 128 bits with AWLEN set to 15. The old free-running counter changed data during stalls. The revised design advances only on a handshake and holds WLAST through the final stall. A directed test pauses for three cycles before every beat and checks data and WLAST.

## Vivado 2019.2 · xc7k325tffg900 / top_all

来源 / Source · test111/axiddr3_test3

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl

Run behavioral simulation from sim_1 using Run All.


Historical routed WNS / WHS (ns) · .182 / .037 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
