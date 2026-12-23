# 从 DDS 到 AD9767 · 数字输出联调 · DDS to AD9767 · Digital output

原工程由 100 MHz 产生 125 MHz，但 DDS 和写时钟原先分属两个时钟域。修订版让两者共用 125 MHz，在时钟锁定后提供配置字。14 位相位、步进 666，对应 125 MHz × 666 / 16384，约 5.081 MHz。输出总线取低 14 位。

The original design generated 125 MHz from 100 MHz but clocked the DDS and DAC interface separately. Both now use 125 MHz with configuration enabled after lock. A 14-bit phase increment of 666 gives about 5.081 MHz. The DAC receives the low 14 bits.

原测试平台实例化了旧端口。我改用实际的 da1_clk、da1_wrt 和 da1_data 检查 256 次输出，确认数据已知并持续变化。这个工程缺少原板 XDC，上板前需补齐管脚、输出时序和时钟相位约束，模拟幅度与频率还需仪器确认。

The previous testbench used obsolete ports. I now check 256 outputs on the current DAC interface for known, changing samples. The original board XDC is missing. Complete the pin, output timing and clock phase constraints before hardware use. Analog amplitude and frequency require instrument measurements.

## Vivado 2019.2 · xc7a35tfgg484 / dac_top

来源 / Source · dac_test

在短路径下的全新可写目录中执行以下命令。打开 build/lab.xpr 后检查 IP 状态和板级约束，再运行综合与实现。

Run in a fresh writable directory with a short path. Open build/lab.xpr and check IP, pin assignments and voltage levels before implementation.

    vivado -mode batch -source create.tcl

Run behavioral simulation from sim_1 using Run All.


保留原作者署名和第三方许可。Original notices and vendor terms apply.
