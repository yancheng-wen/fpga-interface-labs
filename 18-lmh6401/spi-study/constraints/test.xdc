set_property PACKAGE_PIN Y18 [get_ports clk_50MHz]
set_property IOSTANDARD LVCMOS33 [get_ports clk_50MHz]
set_property IOSTANDARD LVCMOS33 [get_ports config_en]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports spi_cs_n]
set_property IOSTANDARD LVCMOS33 [get_ports spi_sclk]
set_property IOSTANDARD LVCMOS33 [get_ports spi_sdi]
set_property IOSTANDARD LVCMOS33 [get_ports spi_sdo]
set_property PACKAGE_PIN M13 [get_ports rst_n]
set_property PACKAGE_PIN K14 [get_ports config_en]
set_property PACKAGE_PIN E16 [get_ports spi_sdo]
set_property PACKAGE_PIN F13 [get_ports spi_sclk]
set_property PACKAGE_PIN E13 [get_ports spi_cs_n]
set_property PACKAGE_PIN D14 [get_ports spi_sdi]

set_property IOSTANDARD LVCMOS33 [get_ports read_en]
set_property PACKAGE_PIN K13 [get_ports read_en]

###########################################################################
# 1. 时钟约束（时序分析的基础）
###########################################################################
# 约束系统主时钟（50MHz，周期20ns）
create_clock -period 20.000 -name clk_50MHz [get_ports clk_50MHz]
# 约束SPI衍生时钟（10MHz，由50MHz 5分频生成，对应代码设计）
create_generated_clock -name spi_sclk -source [get_ports clk_50MHz] -divide_by 5 [get_ports spi_sclk]
# 限制SPI时钟最大频率（手册要求≤50MHz，按实际10MHz约束，留足余量）
set_max_frequency 10 [get_ports spi_sclk]
# 约束SCLK高低电平宽度（手册要求≥10ns，10MHz时钟高/低各50ns，满足要求）
set_min_pulse_width 10 -high [get_ports spi_sclk]
set_min_pulse_width 10 -low [get_ports spi_sclk]

###########################################################################
# 2. 核心时序约束（满足手册tSU/tH/tCSS/tCSH要求）
###########################################################################
# 约束SDI相对于SCLK的建立时间（tSU≥3ns）和保持时间（tH≥3ns）
set_output_delay -setup 3 -reference_clock spi_sclk [get_ports spi_sdi]
set_output_delay -hold 3 -reference_clock spi_sclk [get_ports spi_sdi]

# 约束CS_N相对于SCLK的时序（tCSS≥3ns：CS拉低→SCLK上升；tCSH≥3ns：SCLK上升→CS拉高）
set_output_delay -setup 3 -reference_clock spi_sclk -clock_fall [get_ports spi_cs_n]
set_output_delay -hold 3 -reference_clock spi_sclk -clock_rise [get_ports spi_cs_n]

###########################################################################
# 3. 时序例外约束（优化时序分析，避免无关警告）
###########################################################################
# SPI信号仅与spi_sclk交互，屏蔽与主时钟clk_50MHz的不必要时序检查
set_false_path -from [get_clocks clk_50MHz] -to [get_ports {spi_cs_n spi_sdi}]
set_false_path -from [get_ports {spi_cs_n spi_sdi}] -to [get_clocks clk_50MHz]
# 读使能read_en为控制信号，与SPI时钟无严格时序关联，屏蔽路径检查
set_false_path -from [get_ports read_en] -to [get_clocks spi_sclk]
set_false_path -from [get_clocks spi_sclk] -to [get_ports read_en]


set_property IOSTANDARD LVCMOS33 [get_ports change]
set_property PACKAGE_PIN L13 [get_ports change]
