//Function:处理外部触发，背板触发，软件触发
//Author:Baogang Ding
//Date:2014-2-26

module trig_pro(
input         clk,
input  [1:0]  trig_mode,//说明此卡是外部触发，背板触发，软件触发 中一种  2'b00说明此卡是软件触发，主触发；2'b01说明此卡是硬件触发，主触发；2'b10说明此卡是背板触发，从触发；2'b11全部复位

input         trig_hard,//硬件触发输入
input         trig_soft,//软件触发输入
inout         trig_back,//背板 输入输出

output  reg      trig_back_dir,//背板 对芯片方向控制    1'b1时FPGA to PXI，1'b0  PXI to FPGA

output reg       rst_1
);

reg  ext_trig_out;
reg					trig_hard_reg;
reg		    		trig_soft_reg;
always @(posedge clk)
begin
	trig_hard_reg		<=		trig_hard;
	trig_soft_reg		<=		trig_soft;
end

wire trig_back_in;

assign				trig_back_in    =       trig_back;
assign				trig_back		=		trig_back_dir ? ext_trig_out : 1'hz;



always @(posedge clk)
  begin
     case(trig_mode)
          2'b00: begin      //软件触发
                   if(trig_soft_reg) begin           //正脉冲触发
				                         rst_1 <= 1'b1;
				                     end
				   else              begin
				                       rst_1 <= rst_1;
				                     end
  	  	   	        trig_back_dir   <=    trig_soft_reg;
                   ext_trig_out    <=   ~trig_soft_reg;
                 end
          2'b01:begin       //硬件触发
                   if(trig_hard_reg) begin           //正脉冲触发
				                         rst_1 <= 1'b1;
				                     end
				   else              begin
				                       rst_1 <= rst_1;
				                     end
  	  	   	       trig_back_dir   <=    trig_hard_reg;
                   ext_trig_out    <=   ~trig_hard_reg;
                end
          2'b10:begin       //背板触发
                   if(!trig_back_in) begin           //背板是低有效
				                         rst_1 <= 1'b1;
				                     end
				   else              begin
				                       rst_1 <= rst_1;
				                     end
                end
          2'b11:begin       //清空
	            rst_1            <=  1'b0;	  //默认为0，每次结束实验都要软件复位
                trig_back_dir    <=  1'b0;
	            end
     endcase
  end

endmodule
