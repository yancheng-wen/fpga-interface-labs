# PCIe XDMA | 4 KiB AXI4 test window

Kintex-7 XC7K325T-2 FFG900. Gen2 x4; 100 MHz reference (U8), PERST# AB24.
The generated XDMA endpoint uses one H2C and one C2H channel.
Only aligned 16-byte INCR beats within 0x0000..0x0fff are supported.
One transaction at a time. Write before reading. This RAM is volatile.
After checking board wiring and loading the lab with the Linux XDMA driver,
confirm xdma0 is the lab. Run python3 host.py --write-lab-window.
This overwrites bytes 0..255. Never use it on another device.
ILA probe0 MSB first: link, reset_n, AWVALID/READY, WVALID/READY/LAST,
BVALID/READY/RESP[1:0], ARVALID/READY, RVALID/READY/LAST/RESP[1:0],
AWADDR[10:4], ARADDR[10:4]. Trigger on WVALID and WREADY.
Simulation targets the AXI RAM, not PCIe training or host DMA.

## Rebuild
Use a fresh, short ASCII path and Vivado 2019.2 command prompt.
From the extracted folder:

    vivado -mode batch -source scripts/create.tcl
    vivado -mode batch -source scripts/simulate.tcl
    cd CODEX
    vivado -mode batch -source ../scripts/run.tcl

Trace and implementation reports are written under CODEX.
Testbench coverage is limited to the user RTL. No bitstream or generated vendor IP is included.
Review constraints, board revision and power before using hardware.

[实验说明](https://yancheng-wen.github.io/projects/xdma-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/xdma-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
