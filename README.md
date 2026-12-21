# DDR3 AXI4 loopback / DDR3 突发读写与校验

Vivado 2019.2 · xc7k325tffg900-2 · T26 100 MHz LVCMOS33.
仅适用于匹配的板卡。编程前核对 ip/mig_b.prj 中的完整管脚、存储颗粒、电源及参考时钟。
Check the MIG pin map, memory part, supply and clocks before programming. This test overwrites the first 1024 bytes repeatedly. No physical validation yet.

From a fresh extraction in a short ASCII path, use the Vivado 2019.2 command prompt.
在新解压的短英文路径执行以下命令。生成目录 project，仿真记录 CODEX/trace.csv。
    
    vivado -mode batch -source scripts/create.tcl
    vivado -mode batch -source scripts/simulate.tcl
    cd CODEX
    vivado -mode batch -source ../scripts/run.tcl

The XSim bench uses a behavioral AXI responder, not a DRAM model. Two passing iterations precede an intentional bit flip at index 5. The hardware runs continuously without injection.
XSim 仅验证 AXI 主机。两轮正常后第三轮第 6 拍翻转一位。硬件无故障注入。

ILA probe0 [31] calibration, [30:28] state (0 wait,1 write,2 B,3 AR,4 read,5 pass,6 fail), [27:24] beat, [23:16] passes modulo 256, [15:0] AWVALID AWREADY WVALID WREADY WLAST BVALID BREADY BRESP[1:0] ARVALID ARREADY RVALID RREADY RLAST RRESP[1:0].
Trigger on state 6 or capture state 5. Reset by reprogramming.
Vendor IP is regenerated locally with Vivado. No generated IP or bitstream is distributed.

[实验说明](https://yancheng-wen.github.io/projects/ddr3-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/ddr3-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
