set_property PACKAGE_PIN T26 [get_ports sys_100m]
set_property IOSTANDARD LVCMOS33 [get_ports sys_100m]
create_clock -period 10.000 [get_ports sys_100m]
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

set_max_delay -datapath_only 10 -from [get_cells -hier -filter {NAME =~ *wgray_reg*}] -to [get_cells -hier -filter {NAME =~ *wmeta_reg*}]
set_max_delay -datapath_only 10 -from [get_cells -hier -filter {NAME =~ *rgray_reg*}] -to [get_cells -hier -filter {NAME =~ *rmeta_reg*}]
