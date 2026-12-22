set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7vx690tffg1157-2
create_ip -name axi_10g_ethernet -version 3.1 -module_name net10
set_property -dict [list CONFIG.Statistics_Gathering false CONFIG.SupportLevel 1 CONFIG.autonegotiation false CONFIG.base_kr BASE-R CONFIG.fec false CONFIG.Management_Interface true] [get_ips net10]
set_property generate_synth_checkpoint false [get_files net10.xci]
# Generate the vendor AXI-Lite sequencer locally, without redistributing it.
set net_dir $root/project/lab.srcs/sources_1/ip/net10
generate_target example [get_ips net10]
file copy $net_dir/example_design/net10_axi_lite_sm.v $root/project/net10_axi_lite_sm.v
reset_target all [get_ips net10]
generate_target all [get_ips net10]
if {![llength [glob -nocomplain $net_dir/bd_0/synth/bd_*.v]]} {
    error "Missing 10G subsystem HDL"
}
add_files $root/project/net10_axi_lite_sm.v
create_ip -name axis_data_fifo -version 2.0 -module_name axis_data_fifo_0
set_property -dict [list CONFIG.FIFO_DEPTH 512 CONFIG.TDATA_NUM_BYTES 8 CONFIG.TUSER_WIDTH 1 CONFIG.HAS_TLAST 1 CONFIG.HAS_TKEEP 1 CONFIG.FIFO_MODE 2] [get_ips axis_data_fifo_0]
generate_target all [get_ips axis_data_fifo_0]
source $root/scripts/add.tcl
