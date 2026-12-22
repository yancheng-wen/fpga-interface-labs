add_files [glob $root/rtl/*.v]
add_files -fileset constrs_1 $root/constraints/top.xdc
add_files -fileset sim_1 $root/sim/tb.v
set_property top top [get_filesets sources_1]
set_property top tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
