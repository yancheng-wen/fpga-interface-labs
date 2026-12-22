# Run from an extracted source package in a short ASCII path.
set root [file normalize [file join [file dirname [info script]] ..]]
if {[llength [glob -nocomplain $root/project/*.xpr]]} {
    error "Use a fresh extraction or run implementation in the existing Vivado project."
}
source $root/scripts/create.tcl
launch_runs impl_1 -to_step route_design -jobs 3
wait_on_run impl_1
if {![string match "*route_design Complete*" [get_property STATUS [get_runs impl_1]]]} {
    error "Routing failed. See project/lab.runs/impl_1/runme.log"
}
open_run impl_1
report_timing_summary -file $root/CODEX/timing.rpt
report_utilization -file $root/CODEX/area.rpt
report_drc -file $root/CODEX/drc.rpt
foreach kind {min max} {
    set path [get_timing_paths -delay_type $kind -max_paths 1]
    if {![llength $path] || [get_property SLACK $path] < 0} {
        error "Review $kind timing in CODEX/timing.rpt"
    }
}
write_debug_probes -force $root/CODEX/top.ltx
write_bitstream -force $root/CODEX/top.bit
