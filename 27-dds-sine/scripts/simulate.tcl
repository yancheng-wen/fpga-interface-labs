set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project -force test ./sim_project -part xc7k325tffg900-2
foreach core {dds_compiler_0} { import_ip -files $root/ip/$core/$core.xci }
generate_target simulation [get_ips]
add_files $root/rtl/pipeline.v
add_files -fileset sim_1 $root/sim/tb.v
set_property top tb [get_filesets sim_1]
set_property xsim.simulate.runtime all [get_filesets sim_1]
launch_simulation
close_sim
set dir ./sim_project/test.sim/sim_1/behav/xsim
set fd [open $dir/simulate.log r]
set log [read $fd]
close $fd
if {![string match "*PASS:*" $log]} {error "Self-test failed"}
file copy -force $dir/trace.csv trace.csv
