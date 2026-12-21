set root [file normalize [file join [file dirname [info script]] ..]]
file mkdir $root/CODEX
cd $root/CODEX
create_project lab $root/project -part xc7k325tffg900-2
create_ip -name xdma -version 4.1 -module_name dma
set_property -dict [list CONFIG.mode_selection Advanced CONFIG.pl_link_cap_max_link_width X4 CONFIG.pl_link_cap_max_link_speed 5.0_GT/s CONFIG.axi_data_width 128_bit CONFIG.axisten_freq 125 CONFIG.xdma_axi_intf_mm AXI_Memory_Mapped CONFIG.xdma_rnum_chnl 1 CONFIG.xdma_wnum_chnl 1 CONFIG.axilite_master_en false CONFIG.pf0_device_id 7024] [get_ips dma]

generate_target all [get_ips]
source $root/scripts/add.tcl
