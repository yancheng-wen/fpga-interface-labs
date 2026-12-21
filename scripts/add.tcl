create_ip -name ila -version 6.2 -module_name monitor
set_property -dict [list CONFIG.C_PROBE0_WIDTH 32 CONFIG.C_DATA_DEPTH 2048] [get_ips monitor]
generate_target all [get_ips monitor]
add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/top.xdc
if {[file exists $root/sim/tb.v]} {
 add_files -fileset sim_1 $root/sim/tb.v
 set_property top tb [get_filesets sim_1]
}
set_property top top [get_filesets sources_1]
update_compile_order -fileset sources_1
