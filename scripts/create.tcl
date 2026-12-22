set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7k325tffg900-2
create_ip -name clk_wiz -module_name clocks
set_property -dict [list CONFIG.PRIM_IN_FREQ 100 CONFIG.CLKOUT1_REQUESTED_OUT_FREQ 10 CONFIG.CLKOUT2_USED true CONFIG.CLKOUT2_REQUESTED_OUT_FREQ 200 CONFIG.NUM_OUT_CLKS 2] [get_ips clocks]
foreach core {jesd204_ad9680 jesd204_phy_0} { import_ip -files $root/ip/$core/$core.xci }
create_ip -name ila -version 6.2 -module_name monitor
set_property -dict [list CONFIG.C_PROBE0_WIDTH 292 CONFIG.C_DATA_DEPTH 2048] [get_ips monitor]

generate_target all [get_ips]
add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/top.xdc
add_files -fileset sim_1 [glob $root/sim/*.v]
set_property top top [get_filesets sources_1]
set_property top tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
