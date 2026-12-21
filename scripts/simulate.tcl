set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
exec xvlog.bat ../rtl/checker.v ../sim/tb.v
exec xelab.bat tb -timescale 1ns/1ps -s testbench
puts [exec xsim.bat testbench -runall]
