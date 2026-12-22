set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
exec xvlog.bat ../rtl/serial_write.v ../rtl/profile_writer.v ../rtl/adc_cfg.v ../rtl/scan.v ../sim/tb.v
exec xelab.bat tb -timescale 1ns/1ps -s lab_tb
set log [exec xsim.bat lab_tb -runall]
puts $log
if {![string match "*PASS:*" $log]} {error "Self-test failed"}
