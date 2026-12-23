`timescale 1ns / 1ps

module top(

/**** clk, trig锛宭ed *****/

input clk_100M,   //100M oscillator  绋嬪簭涓婚浣跨敿125M鏃堕挿

input  trig_hard,
inout  trig_back,
output trig_back_dir,       //TRIG0_DIR,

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

clk_wiz_0 u_clk_wiz_0 //PLL
   (
    .clk_out1(clk_ddr3_200M),     // output clk_out1--200M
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

assign rd_data_reflection = 32'hA5A5A5A5;//这两行是假数据，之后要改的
assign rd_size_reflection = 9'd1;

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

        .pcie_mgt_0_rxn(pcie_mgt_0_rxn),
        .pcie_mgt_0_rxp(pcie_mgt_0_rxp),
        .pcie_mgt_0_txn(pcie_mgt_0_txn),
        .pcie_mgt_0_txp(pcie_mgt_0_txp),
        .pcie_ref_clk_clk_n(pcie_ref_clk_clk_n),
        .pcie_ref_clk_clk_p(pcie_ref_clk_clk_p),
        .pcie_rst_n(pcie_rst_n),

        .user_lnk_up_0(user_lnk_up_0)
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
