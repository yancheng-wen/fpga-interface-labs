`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 2026/01/13 18:13:38
// Design Name:
// Module Name: dac_top
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module dac_top(
    input sys_clk,
    input rst_n,

    output              da1_clk,       //AD9767 CH1 clock
    output              da1_wrt,       //AD9767 CH1 enable
    output [13:0]       da1_data      //AD9767 CH1 data output

    );
    //dds
    wire         m_axis_data_tvalid;
    wire         m_axis_phase_tvalid;
    wire [15:0]  m_axis_phase_tdata;
    wire [15:0]  sin;

    wire clk_125m, locked;

    assign da1_data = sin[13:0];

    assign da1_clk  = clk_125m;
	assign da1_wrt  = clk_125m;


clk_wiz_0 clk
   (
    // Clock out ports
    .clk_out1(clk_125m),     // output clk_out1
    // Status and control signals
    .reset(~rst_n), // input reset
    .locked(locked),       // output locked
   // Clock in ports
    .clk_in1(sys_clk));      // input clk_in1

dds_compiler_0 dda_ip_0 (
      .aclk(clk_125m),                                  // input wire aclk
      .s_axis_config_tvalid(locked),            // input wire s_axis_config_tvalid
      //.s_axis_config_tdata({16'b0,config_data_pinc}), // input wire [31 : 0] s_axis_config_tdata
      .s_axis_config_tdata({16'b0,16'd666}),
      .m_axis_data_tvalid(m_axis_data_tvalid),      // output wire m_axis_data_tvalid
      .m_axis_data_tdata(sin),  // output wire [15 : 0] m_axis_data_tdata
      .m_axis_phase_tvalid(m_axis_phase_tvalid),    // output wire m_axis_phase_tvalid
      .m_axis_phase_tdata(m_axis_phase_tdata)      // output wire [15 : 0] m_axis_phase_tdata
    );
endmodule
