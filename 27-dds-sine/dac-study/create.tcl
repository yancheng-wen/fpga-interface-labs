# Vivado 2019.2. Run in a fresh, short writable directory.
set root [file dirname [file normalize [info script]]]
create_project lab $root/build -part xc7a35tfgg484-1
if {[file exists $root/custom]} {
    set_property ip_repo_paths [list $root/custom] [current_project]
    update_ip_catalog
}
foreach pattern {ip/*/*.xci rtl/*.v constraints/*.xdc} {
    foreach f [glob -nocomplain -directory $root $pattern] {add_files -norecurse $f}
}
foreach f [glob -nocomplain -directory $root bd/*.bd] {
    add_files -norecurse $f
    open_bd_design $f
    validate_bd_design
    add_files -norecurse [make_wrapper -files [get_files $f] -top]
}
set_property top dac_top [current_fileset]
update_compile_order -fileset sources_1
add_files -fileset sim_1 $root/sim/tb_dds_sin_gen.v
set_property top tb_dds_sin_gen [get_filesets sim_1]
