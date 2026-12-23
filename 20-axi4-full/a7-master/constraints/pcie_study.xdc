#############SPI Configurate Setting##################

set_property BITSTREAM.CONFIG.UNUSEDPIN Pullup [current_design]
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 33 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]

create_clock -period 10.000 [get_ports sys_clk]
set_property PACKAGE_PIN T26 [get_ports sys_clk]
set_property IOSTANDARD LVCMOS33 [get_ports sys_clk]

set_false_path -from [get_pins {main_control_inst/sample_time_reg[*]/C}]
#set_false_path -from [get_pins main_control_inst/rst_1_reg_replica/C]
set_false_path -from [get_pins main_control_inst/rst_AD_reg/C]

set_false_path -from [get_pins main_control_inst/rst_ddr3_reg/C]

create_clock -period 5 [get_ports sys_clk_p]
set_property PACKAGE_PIN R4 [get_ports sys_clk_p]
set_property IOSTANDARD DIFF_SSTL15 [get_ports sys_clk_p]

# 1. PCIe参考时钟约束
create_clock -period 10.000 -name pcie_ref_clk [get_ports pcie_ref_clk_clk_p]
set_property PACKAGE_PIN U8 [get_ports {pcie_ref_clk_clk_p[0]}]
set_property PACKAGE_PIN U7 [get_ports {pcie_ref_clk_clk_n[0]}]
set_property DIFF_TERM TRUE [get_ports pcie_ref_clk_clk_p]
set_property IOSTANDARD LVDS_25 [get_ports pcie_ref_clk_clk_p]

# 2. PCIe复位
set_property PACKAGE_PIN B12 [get_ports pcie_rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports pcie_rst_n]
set_property PULLUP true [get_ports pcie_rst_n]

# 3. PCIe TX差分对（根据您的引脚）
# 注意：XC7K325T的GTX Quad 0在bank 116
set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_txp[0]}]

set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_txp[1]}]

set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_txp[2]}]

set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_txp[3]}]

# 4. PCIe RX差分对
set_property PACKAGE_PIN M5 [get_ports {pcie_mgt_0_rxn[0]}]
set_property PACKAGE_PIN M6 [get_ports {pcie_mgt_0_rxp[0]}]
set_property PACKAGE_PIN L3 [get_ports {pcie_mgt_0_txn[0]}]
set_property PACKAGE_PIN L4 [get_ports {pcie_mgt_0_txp[0]}]
set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_rxp[0]}]

set_property PACKAGE_PIN P5 [get_ports {pcie_mgt_0_rxn[1]}]
set_property PACKAGE_PIN P6 [get_ports {pcie_mgt_0_rxp[1]}]
set_property PACKAGE_PIN M1 [get_ports {pcie_mgt_0_txn[1]}]
set_property PACKAGE_PIN M2 [get_ports {pcie_mgt_0_txp[1]}]
set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_rxp[1]}]

set_property PACKAGE_PIN R3 [get_ports {pcie_mgt_0_rxn[2]}]
set_property PACKAGE_PIN R4 [get_ports {pcie_mgt_0_rxp[2]}]
set_property PACKAGE_PIN N3 [get_ports {pcie_mgt_0_txn[2]}]
set_property PACKAGE_PIN N4 [get_ports {pcie_mgt_0_txp[2]}]
set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_rxp[2]}]

set_property PACKAGE_PIN T5 [get_ports {pcie_mgt_0_rxn[3]}]
set_property PACKAGE_PIN T6 [get_ports {pcie_mgt_0_rxp[3]}]
set_property PACKAGE_PIN P1 [get_ports {pcie_mgt_0_txn[3]}]
set_property PACKAGE_PIN P2 [get_ports {pcie_mgt_0_txp[3]}]
set_property IOSTANDARD LVDS_25 [get_ports {pcie_mgt_0_rxp[3]}]

set_property PACKAGE_PIN W22 [get_ports init_calib_complete_0]
set_property PACKAGE_PIN W19 [get_ports user_lnk_up_0]
set_property IOSTANDARD LVCMOS33 [get_ports init_calib_complete_0]
set_property IOSTANDARD LVCMOS33 [get_ports user_lnk_up_0]
