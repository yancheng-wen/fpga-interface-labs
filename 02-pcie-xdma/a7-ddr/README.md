# Artix-7 · 移植时重新核对基址 · Artix-7 · Check the base address

这张图使用 XC7A100T。与 K7 版本相比，最容易忽略的区别是 DDR3 地址段从 0x80000000 开始。复制主机程序时，先在 Address Editor 确认目标窗口，再检查参考时钟、PCIe 复位极性与 MIG 器件配置。

On the XC7A100T the DDR3 region starts at 0x80000000. Before reusing the K7 host program, check the range in Address Editor, the reference clock, PCIe reset polarity and the memory configuration.

## Vivado 2019.2 · xc7a100tfgg484 / design_1_wrapper

来源 / Source · pcie_study

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl



Historical routed WNS / WHS (ns) · .582 / .036 · 仅对应原始版本，修改后需重新实现。Re-run implementation for the edited version.

保留原作者署名和第三方许可。Original notices and vendor terms apply.
