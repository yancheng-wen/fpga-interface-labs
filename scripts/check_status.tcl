set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
exec xvlog.bat ../rtl/link_status.v ../sim/status_tb.v
exec xelab.bat status_tb -timescale 1ns/1ps -s status_check
set log [exec xsim.bat status_check -runall]
puts $log
if {![string match "*PASS:*" $log]} {error "Self-test failed"}
