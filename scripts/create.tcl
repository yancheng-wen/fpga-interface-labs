set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7vx690tffg1157-2
create_ip -name axi_10g_ethernet -version 3.1 -module_name net10
set_property -dict [list CONFIG.Statistics_Gathering false CONFIG.SupportLevel 1 CONFIG.autonegotiation false CONFIG.base_kr BASE-R CONFIG.fec false CONFIG.Management_Interface false] [get_ips net10]
set_property generate_synth_checkpoint false [get_files net10.xci]
generate_target all [get_ips]
source $root/scripts/add.tcl
