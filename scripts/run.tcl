set root [file normalize [file join [file dirname [info script]] ..]]
cd $root/CODEX
open_project ../project/lab.xpr
launch_runs impl_1 -to_step route_design -jobs 3
wait_on_run impl_1
open_run impl_1
report_timing_summary -file timing.rpt
report_utilization -file area.rpt
report_drc -file drc.rpt
report_io -file io.rpt
