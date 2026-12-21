# 10GBASE-R | IPv4 UDP test source

Virtex-7 XC7VX690T-2 FFG1157; 200 MHz system and independent 156.25 MHz SFP reference required.
The included LMK controller uses a 100 MHz CLKin1 and 50 MHz VCXO. Check board population before use. The MAC waits for configuration readback and PLL lock.
10G IP requires appropriate vendor licenses; design linking alone does not authorize bitstream generation.
Direct isolated link only. Use a dedicated NIC set to 02:00:00:00:00:01,
192.168.10.1/24, UDP 5001. Source: 02:00:00:00:00:02, 192.168.10.2:5000.
No ARP, RX processing, VLAN or retransmission. IPv4 UDP checksum disabled.
Hardware gap: 156250 core cycles. Simulation gap: 4. MAC adds FCS.
After simulation run python scripts/check_udp.py to check all three frames.
For hardware reception run python host.py on the configured PC.
ILA probe0 MSB first: status[7:0], run, TVALID, TREADY, TLAST, TKEEP[7:0], seq[11:0].
Trigger on TVALID and TREADY and TLAST. Signal detect is tied high and TX fault low.
Simulation targets the frame generator before MAC, not the optical transceiver.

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

[实验说明](https://yancheng-wen.github.io/projects/udp10g-lab.html) · [English lab notes](https://yancheng-wen.github.io/en/projects/udp10g-lab.html)

## License

本仓库原创代码按 [MIT](LICENSE) 许可发布。Vivado、厂商 IP 和生成文件适用各自的许可条款。

Original code is licensed under [MIT](LICENSE). Vivado, vendor IP and generated products remain subject to their respective terms.
