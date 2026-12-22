set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
exec xvlog.bat ../rtl/ad9625_jesd_descrambler.v ../rtl/ad9625_jesd_lane_align.v ../rtl/ad9625_jesd_link_rx.v ../rtl/ad9625_transport_unpack.v ../rtl/jesd_pair_sync.v ../sim/tb.v
exec xelab.bat tb -timescale 1ns/1ps -s lab_tb
set log [exec xsim.bat lab_tb -runall]
puts $log
if {![string match "*PASS:*" $log]} {error "Self-test failed"}
