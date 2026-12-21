module top(output lmk_en,lmk_reset,lmk_sync,lmk_csn,lmk_sclk,inout lmk_sdio,
 input sys_clk_p,sys_clk_n,ref_sfp_p,ref_sfp_n,sfp_rx_p,sfp_rx_n,
 output sfp_tx_p,sfp_tx_n,sfp_tx_disable,sfp_en,sfp_tx_rate,sfp_rx_rate);
 wire c200,fb,raw,dclk,locked,clk,done,core_rst;
 IBUFDS ib(.I(sys_clk_p),.IB(sys_clk_n),.O(c200));
 PLLE2_BASE #(.CLKIN1_PERIOD(5.0),.CLKFBOUT_MULT(5),.CLKOUT0_DIVIDE(10)) pll
 (.CLKIN1(c200),.CLKFBIN(fb),.CLKFBOUT(fb),.CLKOUT0(raw),.LOCKED(locked),.RST(1'b0),.PWRDWN(1'b0));
 BUFG buf100(.I(raw),.O(dclk));
 reg [15:0] hold=0;
 always @(posedge dclk) if(!locked) hold<=0; else if(!hold[15]) hold<=hold+1'b1;
 wire clocks_ready;
 assign lmk_en=1; assign lmk_reset=0; assign lmk_sync=0;
 lmk_clock_control clocks(.clk(dclk),.rst_n(hold[15]),.csn(lmk_csn),.sclk(lmk_sclk),.sdio(lmk_sdio),.ready(clocks_ready));
 wire reset=!hold[15] || !clocks_ready;
 wire [7:0] status,keep;
 wire [63:0] data;
 wire [31:0] seq;
 wire valid,ready,last;
 assign sfp_en=1; assign sfp_tx_rate=1; assign sfp_rx_rate=1;
 (* ASYNC_REG="TRUE" *) reg [3:0] run=0;
 wire down=core_rst || !done;
 always @(posedge clk or posedge down)
   if(down) run<=0; else run<={run[2:0],1'b1};
 udp_source src(clk,!run[3],ready,data,keep,valid,last,seq);
 net10 port10(.refclk_p(ref_sfp_p),.refclk_n(ref_sfp_n),.dclk(dclk),.reset(reset),
 .coreclk_out(clk),.resetdone_out(done),.areset_datapathclk_out(core_rst),
 .tx_axis_aresetn(run[3]),.rx_axis_aresetn(run[3]),.tx_ifg_delay(8'b0),
 .rxp(sfp_rx_p),.rxn(sfp_rx_n),.txp(sfp_tx_p),.txn(sfp_tx_n),.tx_disable(sfp_tx_disable),
 .signal_detect(1'b1),.tx_fault(1'b0),.sim_speedup_control(1'b0),.pcspma_status(status),
 .mac_tx_configuration_vector(80'd2),.mac_rx_configuration_vector(80'd2),.pcs_pma_configuration_vector(536'b0),
 .s_axis_tx_tdata(data),.s_axis_tx_tvalid(valid),.s_axis_tx_tready(ready),.s_axis_tx_tlast(last),
 .s_axis_tx_tkeep(keep),.s_axis_tx_tuser(1'b0),.s_axis_pause_tvalid(1'b0),.s_axis_pause_tdata(16'b0));
 monitor ila(.clk(clk),.probe0({status,run[3],valid,ready,last,keep,seq[11:0]}));
endmodule
