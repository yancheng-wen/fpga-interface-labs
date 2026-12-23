# FPGA 接口开发与调试笔记

我把工程中用过的 FPGA 接口整理为 29 个专题，部分专题包含多个独立的 Vivado 工程。点击目录可查看源码、引脚约束、仿真和各自的 README。中英文笔记记录了硬件连接、配置依据和调试过程。

Each directory contains a standalone Vivado project. Open its README for board requirements and build steps. The notes include schematics, signal traces and debugging details.

NOTE 编号按主题排列，目录前缀保留原始编号，方便继续使用已有链接。

Notes are grouped by topic. Directory prefixes retain their original IDs to keep existing links valid.

## 总线与存储 / Buses and Memory

| NOTE | 目录 / Directory | 接口 | 调试笔记 / Notes |
| --- | --- | --- | --- |
| 01 | [axi4-lite](./19-axi4-lite/) | AXI4-Lite 寄存器读写 | [中文](https://yancheng-wen.github.io/projects/axi4-lite-lab.html) · [English](https://yancheng-wen.github.io/en/projects/axi4-lite-lab.html) |
| 02 | [axi4-full](./20-axi4-full/) | AXI4 Full 突发读写 | [中文](https://yancheng-wen.github.io/projects/axi4-full-lab.html) · [English](https://yancheng-wen.github.io/en/projects/axi4-full-lab.html) |
| 03 | [axi4-stream](./21-axi4-stream/) | AXI4-Stream 数据传输 | [中文](https://yancheng-wen.github.io/projects/axi4-stream-lab.html) · [English](https://yancheng-wen.github.io/en/projects/axi4-stream-lab.html) |
| 04 | [async-fifo](./22-async-fifo/) | 异步 FIFO 与跨时钟域传输 | [中文](https://yancheng-wen.github.io/projects/async-fifo-lab.html) · [English](https://yancheng-wen.github.io/en/projects/async-fifo-lab.html) |
| 05 | [ddr3-axi](./01-ddr3-axi/) | DDR3 MIG 读写控制 | [中文](https://yancheng-wen.github.io/projects/ddr3-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ddr3-lab.html) |
| 06 | [pcie-xdma](./02-pcie-xdma/) | PCIe XDMA 数据传输 | [中文](https://yancheng-wen.github.io/projects/xdma-lab.html) · [English](https://yancheng-wen.github.io/en/projects/xdma-lab.html) |
| 07 | [ft601](./14-ft601/) | FT601 USB 3.0 高速数据传输 | [中文](https://yancheng-wen.github.io/projects/ft601-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ft601-lab.html) |

## 高速串行与采集 / High-Speed Serial Links and Acquisition

| NOTE | 目录 / Directory | 接口 | 调试笔记 / Notes |
| --- | --- | --- | --- |
| 08 | [jesd204b](./09-jesd204b/) | JESD204B 数据接收 | [中文](https://yancheng-wen.github.io/projects/jesd204b-lab.html) · [English](https://yancheng-wen.github.io/en/projects/jesd204b-lab.html) |
| 09 | [ad9625](./17-ad9625/) | AD9625 JESD204B 链路同步与数据解包 | [中文](https://yancheng-wen.github.io/projects/ad9625-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ad9625-lab.html) |
| 10 | [lvds-ads4249](./06-lvds-ads4249/) | ADS4249 LVDS 采集与对齐 | [中文](https://yancheng-wen.github.io/projects/lvds-lab.html) · [English](https://yancheng-wen.github.io/en/projects/lvds-lab.html) |
| 11 | [ad9653](./15-ad9653/) | AD9653 四通道串行 LVDS 采集与对齐 | [中文](https://yancheng-wen.github.io/projects/ad9653-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ad9653-lab.html) |
| 12 | [camera-link](./07-camera-link/) | Camera Link 图像接收 | [中文](https://yancheng-wen.github.io/projects/camera-link-lab.html) · [English](https://yancheng-wen.github.io/en/projects/camera-link-lab.html) |

## 网络 / Networking

| NOTE | 目录 / Directory | 接口 | 调试笔记 / Notes |
| --- | --- | --- | --- |
| 13 | [rgmii-gmii](./04-rgmii-gmii/) | RGMII/GMII 千兆通信 | [中文](https://yancheng-wen.github.io/projects/rgmii-lab.html) · [English](https://yancheng-wen.github.io/en/projects/rgmii-lab.html) |
| 14 | [sgmii](./08-sgmii/) | SGMII 千兆串行通信 | [中文](https://yancheng-wen.github.io/projects/sgmii-lab.html) · [English](https://yancheng-wen.github.io/en/projects/sgmii-lab.html) |
| 15 | [arp-icmp](./23-arp-icmp/) | FPGA 以太网 ARP 与 ICMP | [中文](https://yancheng-wen.github.io/projects/arp-icmp-lab.html) · [English](https://yancheng-wen.github.io/en/projects/arp-icmp-lab.html) |
| 16 | [gbe-udp](./24-gbe-udp/) | FPGA 千兆 UDP 协议栈 | [中文](https://yancheng-wen.github.io/projects/gbe-udp-lab.html) · [English](https://yancheng-wen.github.io/en/projects/gbe-udp-lab.html) |
| 17 | [10gbe-udp](./03-10gbe-udp/) | 万兆以太网 UDP | [中文](https://yancheng-wen.github.io/projects/udp10g-lab.html) · [English](https://yancheng-wen.github.io/en/projects/udp10g-lab.html) |

## 时钟、转换与控制 / Clocking, Conversion and Control

| NOTE | 目录 / Directory | 接口 | 调试笔记 / Notes |
| --- | --- | --- | --- |
| 18 | [lmk04828](./05-lmk04828/) | LMK04828 时钟配置 | [中文](https://yancheng-wen.github.io/projects/lmk04828-lab.html) · [English](https://yancheng-wen.github.io/en/projects/lmk04828-lab.html) |
| 19 | [lmh6401](./18-lmh6401/) | LMH6401 可编程增益放大器控制 | [中文](https://yancheng-wen.github.io/projects/lmh6401-lab.html) · [English](https://yancheng-wen.github.io/en/projects/lmh6401-lab.html) |
| 20 | [ads127l18](./10-ads127l18/) | ADS127L18 多通道采集 | [中文](https://yancheng-wen.github.io/projects/ads127l18-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ads127l18-lab.html) |
| 21 | [ad7172](./16-ad7172/) | AD7172 高精度 ADC 数据采集 | [中文](https://yancheng-wen.github.io/projects/ad7172-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ad7172-lab.html) |
| 22 | [ad5676r](./11-ad5676r/) | AD5676R 多通道输出 | [中文](https://yancheng-wen.github.io/projects/ad5676r-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ad5676r-lab.html) |
| 23 | [ad9767](./12-ad9767/) | AD9767 波形输出 | [中文](https://yancheng-wen.github.io/projects/ad9767-lab.html) · [English](https://yancheng-wen.github.io/en/projects/ad9767-lab.html) |
| 24 | [rs485](./13-rs485/) | RS485 半双工通信 | [中文](https://yancheng-wen.github.io/projects/rs485-lab.html) · [English](https://yancheng-wen.github.io/en/projects/rs485-lab.html) |
| 25 | [uart](./29-uart/) | UART 字节回环与奇偶校验 | [中文](https://yancheng-wen.github.io/projects/uart-lab.html) · [English](https://yancheng-wen.github.io/en/projects/uart-lab.html) |

## 信号处理 / Signal Processing

| NOTE | 目录 / Directory | 接口 | 调试笔记 / Notes |
| --- | --- | --- | --- |
| 26 | [adc-decimation](./25-adc-decimation/) | ADC 数据抽取与滑动平均 | [中文](https://yancheng-wen.github.io/projects/adc-decimation-lab.html) · [English](https://yancheng-wen.github.io/en/projects/adc-decimation-lab.html) |
| 27 | [adc-baseline](./26-adc-baseline/) | ADC 基线测量与零偏校正 | [中文](https://yancheng-wen.github.io/projects/adc-baseline-lab.html) · [English](https://yancheng-wen.github.io/en/projects/adc-baseline-lab.html) |
| 28 | [dds-sine](./27-dds-sine/) | DDS IP 核正弦波生成 | [中文](https://yancheng-wen.github.io/projects/dds-sine-lab.html) · [English](https://yancheng-wen.github.io/en/projects/dds-sine-lab.html) |
| 29 | [fft-window](./28-fft-window/) | FFT 频谱分析与加窗处理 | [中文](https://yancheng-wen.github.io/projects/fft-window-lab.html) · [English](https://yancheng-wen.github.io/en/projects/fft-window-lab.html) |

## 板级调试工程 / Board examples

- [Kintex-7 · XDMA 直连 DDR3 / Kintex-7 · XDMA to DDR3](./02-pcie-xdma/k7-ddr/)
- [双通路 · 数据搬运与寄存器控制 / Separate DMA and register paths](./02-pcie-xdma/k7-dual/)
- [MIG 原生端口 · 分开看命令与数据 / MIG Native · Commands and data](./01-ddr3-axi/native/)
- [Kintex-7 · 两个主机共享 DDR3 / Kintex-7 · Two masters sharing DDR3](./20-axi4-full/k7-shared/)
- [AXI-Lite · 从地址窗口到寄存器 / AXI-Lite · From window to registers](./19-axi4-lite/k7-bram/)
- [Artix-7 · 移植时重新核对基址 / Artix-7 · Check the base address](./02-pcie-xdma/a7-ddr/)
- [单通道 SPI · 从片选定位一帧 / Single-channel SPI · Locate a frame](./18-lmh6401/spi-study/)
- [UART · 字节回环与奇偶校验 / UART · Loopback and Parity](./29-uart/)
- [从 DDS 到 AD9767 · 数字输出联调 / DDS to AD9767 · Digital output](./27-dds-sine/dac-study/)
- [Artix-7 · 隔离板内 AXI 主机 / Artix-7 · Isolate the local master](./20-axi4-full/a7-master/)

## 使用方法 / Getting started

1. 下载仓库 ZIP 或执行 `git clone https://github.com/yancheng-wen/fpga-interface-labs.git`。只下载单个接口可用对应笔记中的 ZIP 按钮。
2. 进入目标目录，按该目录的 README 选择 Vivado 版本并运行仿真、构建脚本。各目录独立使用。
3. 上板前核对 FPGA 型号、引脚、电平、参考时钟和外设。JESD204B 等 IP 还需核对授权和评估时限。

Clone this repository or download an individual ZIP from its notes. Run the documented commands inside the selected directory. Before programming, verify the part, pinout, I/O voltages, clocks, peripherals and IP licenses.

## 许可 / Licensing

各目录保留原有 LICENSE。厂商 IP 及其生成文件按厂商授权使用。

See LICENSE in each directory. Vendor IP and generated products remain subject to their respective licenses.
