set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project ddr3_lab $root/project -part xc7k325tffg900-2
create_ip -name mig_7series -version 4.2 -vendor xilinx.com -library ip -module_name system_top_mig_7series_0_0
set mig [get_ips system_top_mig_7series_0_0]
set_property CONFIG.XML_INPUT_FILE $root/ip/mig_b.prj $mig
create_ip -name ila -vendor xilinx.com -library ip -module_name lab_ila
set_property -dict [list CONFIG.C_PROBE0_WIDTH 32 CONFIG.C_DATA_DEPTH 2048] [get_ips lab_ila]
generate_target all [get_ips]
source $root/scripts/add.tcl

