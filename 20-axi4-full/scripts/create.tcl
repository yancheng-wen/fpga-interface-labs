set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7k325tffg900-2

create_ip -name mig_7series -version 4.2 -vendor xilinx.com -library ip -module_name system_top_mig_7series_0_0
set mig [get_ips system_top_mig_7series_0_0]
set_property CONFIG.XML_INPUT_FILE $root/ip/mig_b.prj $mig

create_ip -name ila -version 6.2 -module_name monitor
set_property -dict [list CONFIG.C_PROBE0_WIDTH 32 CONFIG.C_DATA_DEPTH 2048] [get_ips monitor]

generate_target all [get_ips]
add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/top.xdc
add_files -fileset sim_1 $root/sim/tb.v
set_property top top [get_filesets sources_1]
set_property top tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
