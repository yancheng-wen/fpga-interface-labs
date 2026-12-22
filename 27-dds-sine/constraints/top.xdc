set_property PACKAGE_PIN T26 [get_ports sys_100m]
set_property IOSTANDARD LVCMOS33 [get_ports sys_100m]
create_clock -period 10.000 [get_ports sys_100m]
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

create_generated_clock -name sample_clk -source [get_ports sys_100m] -divide_by 20 [get_pins divclk_reg/Q]
