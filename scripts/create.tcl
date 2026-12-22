set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7vx690tffg1761-2
create_ip -name gig_ethernet_pcs_pma -version 16.1 -module_name sgmii_pcs
set_property -dict [list CONFIG.Standard SGMII CONFIG.Management_Interface false CONFIG.SupportLevel Include_Shared_Logic_in_Core] [get_ips sgmii_pcs]
create_ip -name ila -version 6.2 -module_name monitor
set_property -dict [list CONFIG.C_PROBE0_WIDTH 64 CONFIG.C_DATA_DEPTH 2048] [get_ips monitor]

generate_target all [get_ips]
add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/top.xdc
add_files -fileset sim_1 $root/sim/tb.v
set_property top top [get_filesets sources_1]
set_property top tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
