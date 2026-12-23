# Vivado 2019.2. Run in a fresh, short writable directory.
set root [file dirname [file normalize [info script]]]
create_project lab $root/build -part xc7k325tffg900-2
if {[file exists $root/custom]} {
    set_property ip_repo_paths [list $root/custom] [current_project]
    update_ip_catalog
}
foreach pattern {ip/*/*.xci rtl/*.v constraints/*.xdc} {
    foreach f [glob -nocomplain -directory $root $pattern] {add_files -norecurse $f}
}
foreach f [glob -nocomplain -directory $root bd/*.bd] {
    # Resolve the MIG configuration in a generated copy. Keep the original BD intact.
    set ch [open $f r]
    set data [read $ch]
    close $ch
    foreach cfg [glob $root/bd/ip/*/mig_?.prj] {
        set data [string map [list [file tail $cfg] $cfg] $data]
    }
    file mkdir $root/generated
    set f $root/generated/[file tail $f]
    file copy $root/bd/ui $root/generated/ui
    set ch [open $f w]
    puts -nonewline $ch $data
    close $ch
    add_files -norecurse $f
    open_bd_design $f
    validate_bd_design
    add_files -norecurse [make_wrapper -files [get_files $f] -top]
}
set_property top top_all [current_fileset]
update_compile_order -fileset sources_1
add_files -fileset sim_1 $root/sim/tb.v
set_property top tb [get_filesets sim_1]
