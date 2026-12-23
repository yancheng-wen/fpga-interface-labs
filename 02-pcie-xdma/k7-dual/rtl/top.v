`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 2026/02/23 13:46:31
// Design Name:
// Module Name: top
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


module top(

/**** clk, trig锛宭ed *****/

input clk_100M,   //100M oscillator  绋嬪簭涓婚浣跨敿125M鏃堕挿
//
//output              PAR_DIR,
//output              PERR_DIR,
//output              TRIG0_DIR,
//output              TRIG1_DIR,

input  trig_hard,
inout  trig_back,
output trig_back_dir,       //TRIG0_DIR,


//output                    LED1,
//output                    LED2,
//output                    LED3,
//

/**** ADC  AD9251BCPZ-80 interface *****/

output         CS_AD,
output         sclk_AD,
inout          mosi_miso_AD,

input  [13:0]  DinA,
input          DCOA,       //Channel B Data Clock Digital Output.
input          ORA,        //Channel A Out-of-Range Digital Output

input  [13:0]  DinB,
input          DCOB,       //Channel B Data Clock Digital Output.
input          ORB,        //Channel B Out-of-Range Digital Output

output         SYNC,       //SYNC Input Timing Requirements , Later modifications
output         PDWN,       //configure  0锛? PDWN low = run device, normal operation.
output         OEB,        //configure  0锛? Enable Channel A and Channel B digital outputs if low
output         clk_adc  ,   //12.5M

/**** DAC MAX5875              *****/
output   dac_clk_p,
output   dac_clk_n,
output [15:0] DAC1_DA,
//output [15:0] DAC1_DB,

output    DAC1_PD,
output    DAC1_XOR,

/****       DDR3  X4 =  2GB     *****/
  output [14:0]DDR3_chip_addr,
  output [2:0]DDR3_chip_ba,
  output DDR3_chip_cas_n,
  output [0:0]DDR3_chip_ck_n,
  output [0:0]DDR3_chip_ck_p,
  output [0:0]DDR3_chip_cke,
  output [0:0]DDR3_chip_cs_n,
  output [3:0]DDR3_chip_dm,
  inout [31:0]DDR3_chip_dq,
  inout [3:0]DDR3_chip_dqs_n,
  inout [3:0]DDR3_chip_dqs_p,
  output [0:0]DDR3_chip_odt,
  output DDR3_chip_ras_n,
  output DDR3_chip_reset_n,
  output DDR3_chip_we_n,
/**** pxie Target interface *****/
  input [3:0]pcie_mgt_0_rxn,
  input [3:0]pcie_mgt_0_rxp,
  output [3:0]pcie_mgt_0_txn,
  output [3:0]pcie_mgt_0_txp,
  input [0:0]pcie_ref_clk_clk_n,
  input [0:0]pcie_ref_clk_clk_p,
  input pcie_rst_n


);

wire	 		rst_1		   ;
wire    [1:0]   trig_mode      ;
wire            trig_soft      ;



wire            locked         ;
wire            pxi_clk;

wire            clk_ddr3_200M  ;
wire            clk_12_5M      ;

clk_wiz_0 u_clk_wiz_0 //PLL
   (
    .clk_out1(clk_ddr3_200M),     // output clk_out1--200M
    .clk_out2(clk_12_5M),     // output clk_out3--12.5M
    // Status and control signals
    .locked(locked),       // output locked
   // Clock in ports
    .clk_in1(clk_100M)  // input clk_in1
    );
/* ADC config  */
assign         PDWN = 1'b0;
assign         OEB  = 1'b0;
assign         SYNC = 1'b0;  //SYNC Input Timing Requirements , Later modifications , datasheet



wire rst_AD;
wire rst_AD_locaL;

assign  dac_clk_p = pxi_clk;
assign  dac_clk_n = pxi_clk;



reg [13:0] DinA_R;
reg ORA_R;
reg [13:0] DinB_S;
reg ORB_S;
wire  over_flow;

always@(posedge DCOA )
begin
    DinA_R<=DinA;
    ORA_R <=ORA;
end

always@(posedge DCOB )
begin
    DinB_S<=DinB;
    ORB_S <=ORB;
end


assign    over_flow =(ORA_R||ORB_S);
assign    clk_adc = clk_12_5M;


 //active high, 1 to 0;
wire [12:0]BRAM_PORTA_0_addr;
//wire pxi_clk;
wire [31:0]BRAM_PORTA_0_din;
wire [31:0]BRAM_PORTA_0_dout;
wire BRAM_PORTA_0_en;
wire BRAM_PORTA_0_rst;
wire [3:0]BRAM_PORTA_0_we;
//(*MARK_DEBUG = "true"*)
wire ui_clk_ddr3_fifo;
wire init_calib_complete_0;
wire ddr3_locked;
wire user_lnk_up_0;
wire          rden_ddr3_0;
wire [127:0]  data_ddr3_0;
wire [7:0]    rd_size_ddr3_0;
wire [31:0]  count_ddr3_PC_0;

wire            rst_fifo            ;
wire			rst_xfft			;
wire	[9:0]   Nf0_R				;
wire	[9:0]   Nf1_R				;
wire	[9:0]   Nf2_R				;
wire	[9:0]   Nf0_S				;
wire	[9:0]   Nf1_S				;
wire	[9:0]   Nf2_S				;
wire	[3:0]   density_ratio_b		;
wire	[15:0]  change_rt			;
wire	        symbol				;
wire	        symb_on				;
wire	[15:0]  sym_time			;
wire	[31:0]  sample_time	;






wire	[31:0]  rd_data_count		;
wire	[31:0]  fifo_real_dout      ;

 wire    rd_en_reflection  ;
 wire [31:0]   rd_data_reflection;
 wire [8:0]   rd_size_reflection;

wire    freq_1_3_in;

wire rst_ddr3;



trig_pro trig_pro(
.clk            (pxi_clk        ),
.trig_mode      (trig_mode      ),
.trig_hard      (trig_hard      ),
.trig_soft      (trig_soft      ),
.trig_back      (trig_back      ),
.trig_back_dir  (trig_back_dir  ),
.rst_1          (rst_1          )
);


//design
design_ddr3_pxie_wrapper u_design_ddr3_pxie_wrapper
       (.BRAM_PORTA_0_addr(BRAM_PORTA_0_addr),
        .BRAM_PORTA_0_clk(pxi_clk),
        .BRAM_PORTA_0_din(BRAM_PORTA_0_din),
        .BRAM_PORTA_0_dout(BRAM_PORTA_0_dout),
        .BRAM_PORTA_0_en(BRAM_PORTA_0_en),
        .BRAM_PORTA_0_rst(BRAM_PORTA_0_rst),
        .BRAM_PORTA_0_we(BRAM_PORTA_0_we),
        .DDR3_chip_addr(DDR3_chip_addr),
        .DDR3_chip_ba(DDR3_chip_ba),
        .DDR3_chip_cas_n(DDR3_chip_cas_n),
        .DDR3_chip_ck_n(DDR3_chip_ck_n),
        .DDR3_chip_ck_p(DDR3_chip_ck_p),
        .DDR3_chip_cke(DDR3_chip_cke),
        .DDR3_chip_cs_n(DDR3_chip_cs_n),
        .DDR3_chip_dm(DDR3_chip_dm),
        .DDR3_chip_dq(DDR3_chip_dq),
        .DDR3_chip_dqs_n(DDR3_chip_dqs_n),
        .DDR3_chip_dqs_p(DDR3_chip_dqs_p),
        .DDR3_chip_odt(DDR3_chip_odt),
        .DDR3_chip_ras_n(DDR3_chip_ras_n),
        .DDR3_chip_reset_n(DDR3_chip_reset_n),
        .DDR3_chip_we_n(DDR3_chip_we_n),

        .clk_ddr3_200M(clk_ddr3_200M),//
        .count_ddr3_PC_0(sample_time   ),
        .data_ddr3_0(data_ddr3_0),
        .ddr3_locked(ddr3_locked),
        .ddr3_rst_n(rst_ddr3  ),
        .init_calib_complete_0(init_calib_complete_0),
        .pcie_mgt_0_rxn(pcie_mgt_0_rxn),
        .pcie_mgt_0_rxp(pcie_mgt_0_rxp),
        .pcie_mgt_0_txn(pcie_mgt_0_txn),
        .pcie_mgt_0_txp(pcie_mgt_0_txp),
        .pcie_ref_clk_clk_n(pcie_ref_clk_clk_n),
        .pcie_ref_clk_clk_p(pcie_ref_clk_clk_p),
        .pcie_rst_n(pcie_rst_n),
        .rd_size_ddr3_0(rd_size_ddr3_0),
        .rden_ddr3_0(rden_ddr3_0),
        .ui_clk_ddr3_fifo(ui_clk_ddr3_fifo),
        .user_lnk_up_0(user_lnk_up_0)
        );

phase_top phase_top_inst(
    .clk    (pxi_clk),
    .rst_1(rst_1),

    .ui_clk         (ui_clk_ddr3_fifo      )  ,
    .rd_en_ddr      (rden_ddr3_0   )  ,
    .rd_data_ddr    (data_ddr3_0)  ,
    .rd_size_ddr    (rd_size_ddr3_0)  ,

    .pxi_clk( pxi_clk ),//
    .rd_en_reflection  (rd_en_reflection),
    .rd_data_reflection(rd_data_reflection),
    .rd_size_reflection(rd_size_reflection),

    .DAC1_DA(DAC1_DA),//
    //.DAC1_DB(   ),
    .DAC1_PD(DAC1_PD),
    .DAC1_XOR(DAC1_XOR)

);

main_control main_control_inst(
    .bram_addr          (BRAM_PORTA_0_addr  ),
    .bram_clk           (pxi_clk   ),
    .bram_wrdata        (BRAM_PORTA_0_din   ),
    .bram_rddata        (BRAM_PORTA_0_dout  ),
    .bram_en            (BRAM_PORTA_0_en    ),
    .bram_rst           (BRAM_PORTA_0_rst   ),
    .bram_we            (BRAM_PORTA_0_we    ),



	.rst_fifo			(rst_fifo			),
	.rst_xfft			(rst_xfft			),
	.rst_ddr3           (rst_ddr3),//0 reset
	.Nf0_R				(Nf0_R				),
	.Nf1_R				(Nf1_R				),
	.Nf2_R				(Nf2_R				),
	.Nf0_S				(Nf0_S				),
    .Nf1_S				(Nf1_S				),
    .Nf2_S				(Nf2_S				),
    .density_ratio_b	(density_ratio_b	),
    .change_rt			(change_rt			),
    .symbol				(symbol				),
    .symb_on			(symb_on			),
    .sym_time			(sym_time			),
    .sample_time    	(sample_time	),

    .freq_1_3_in        (freq_1_3_in),

    .trig_mode          (trig_mode),
    .trig_soft			(trig_soft	 ),
	.rst_AD             (rst_AD),


    .rd_en              (rd_en_reflection),
    .rd_data_count		(rd_size_reflection		),
    .fifo_real_dout     (rd_data_reflection)

);







endmodule
