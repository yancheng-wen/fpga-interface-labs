`timescale 1ns / 1ps

module axi_ddr(

input 						ui_clk		,  //ui_clk，目前为400Mhz/4=100Mhz，DDR核输出
input 						rst_n	,  //~ui_clk_sync_rst；DDR核输出
input       [31:0]          count_ddr3_PC,//上位机下发的

//AXI 写ID 突发、地址递增等配置
output		[3:0] 			m_axi_awid       ,     //写事务 ID 4'b0000；
output 		[7:0]			m_axi_awlen      ,     //突发长度16，配置8'd15 ， 实际传输次数 = awlen + 1（AXI 突发长度从 0 开始计数）。
output 		[2:0]			m_axi_awsize     ,     //定义每次数据传输的字节数（即数据宽度），配置为3'd4，2^4传输16Bytes=128bit数据
output 		[1:0]			m_axi_awburst    ,     //突发传输类型（Burst Type），配置为2'b01（INCR）：地址递增，递增步长 = awsize（如 awsize=2 表示每次 +4 Bytes）。
output		[0:0] 			m_axi_awlock     ,     //标记事务是否为原子操作（防止其他 Master 干扰）。1'b0（Normal）：普通传输。
output 		[3:0]			m_axi_awcache    ,     //缓存属性，配置读时缓存，其他不缓存
output		[2:0] 			m_axi_awprot     ,     //定义访问权限和安全级别。非特权,安全，数据访问
output		[3:0] 			m_axi_awqos      ,	   //服务质量，配置为4'b0000；

//AXI的写地址通道
output 		reg	[29:0] 		m_axi_awaddr 	 ,  //注意修改，2片DDR为1GB，4片为2GB
output 		reg 			m_axi_awvalid    ,
input 						    m_axi_awready    ,

//AXI的写数据通道
output  		     [127:0]	m_axi_wdata      ,
output 		                             [15:0]		m_axi_wstrb      ,   //AXI 写数据通道的字节选通信号，128-bit总线目前配置为：16‘b1111_1111_1111_1111；
output     				    m_axi_wlast      ,
output reg 					m_axi_wvalid     ,
input 						    m_axi_wready     ,

//AXI的写响应通道
input 		                        [3:0]			m_axi_bid        ,   //写响应事务 ID=m_axi_awid  Slave → Master
input 		                        [1:0]			m_axi_bresp      ,   //写响应状态 	00 (OKAY)：正常完成  Slave → Master
input 						    m_axi_bvalid     ,   //写响应有效标志  Slave → Master
output  reg 				    m_axi_bready     ,   //接收响应就绪标志Master → Slave
//AXI 读ID 突发、地址递增等配置    //与写ID配置类似
output 		                        [3:0]	        m_axi_arid       ,
output 		                        [7:0]			m_axi_arlen      ,
output 		                        [2:0]			m_axi_arsize     ,
output 		                        [1:0]			m_axi_arburst    ,
output 		                        [0:0]			m_axi_arlock     ,
output 		                        [3:0]			m_axi_arcache    ,
output		                        [2:0]			m_axi_arprot     ,
output 		                        [3:0]			m_axi_arqos 	 ,

//AXI的读地址通道
output  reg    [29:0]			m_axi_araddr = 30'd0    ,
output   					    m_axi_arvalid    ,
input 					   	    m_axi_arready    ,


//AXI的读数据通道
input 		    [3:0]			m_axi_rid        ,   //=  m_axi_arid
input	   	    [127:0] 		m_axi_rdata      ,
input		    [1:0]	 		m_axi_rresp      ,
input 				     		m_axi_rlast      ,
input 				    		m_axi_rvalid     ,
output      			    	m_axi_rready     ,

input                   init_calib_complete_0,


//顺序 保存了参考、测量、密度1、密度2、密度3数据；FIFO必须是0延时的
output        rden_ddr3,
input [127:0]  data_ddr3,
input [7:0]    rd_size_ddr3,

input read_ddr,

output reg [7:0]   ddr3_status

// input  rst_fifo

);

assign   m_axi_awid       =		4'b0000		; //写事务 ID
assign   m_axi_awlen      =		8'd15	    ;  //突发长度
assign   m_axi_awsize     =		3'd4	    ;
assign   m_axi_awburst    =		2'b01	    ;
assign   m_axi_awlock     =		1'b0	    ;
assign   m_axi_awcache    =		4'b0010     ;
assign   m_axi_awprot     =		3'b000	    ;
assign   m_axi_awqos      =		4'b0000	    ;


assign	 m_axi_wstrb	  =     16'hffff    ;        //{(128/8){1'b1}}


//PXIE不使用，网口使用
assign   m_axi_arid		  =		4'b0000		;
assign   m_axi_arlen      =     8'd15       ;
assign   m_axi_arsize     =     3'd4        ;
assign   m_axi_arburst    =     2'b01       ;
assign   m_axi_arlock     =     1'b0        ;
assign   m_axi_arcache    =     4'b0010     ;
assign   m_axi_arprot     =     3'b000      ;
assign   m_axi_arqos 	  =     4'b0000     ;

//assign   m_axi_araddr     =     30'd0;
//assign   m_axi_arvalid    =     1'd0;
//assign   m_axi_rready     =     1'd0;

localparam  ddr3_idle               =      8'd1;
localparam  ddr3_wr_wait0           =      8'd2;
localparam  ddr3_wr_address         =      8'd3;
localparam  ddr3_wr_data            =      8'd4;
localparam  ddr3_wr_response        =      8'd5;
localparam  ddr3_wr_wait1           =      8'd6;
localparam  ddr3_wr_wait2           =      8'd7;
localparam  ddr3_wr_wait3           =      8'd8;
localparam  ddr3_wr_wait4           =      8'd9;
localparam  ddr3_wr_end             =      8'd10;

localparam  ddr3_rd_address = 8'd11;
localparam  ddr3_rd_data    = 8'd12;
localparam  ddr3_rd_end     = 8'd13;

reg [7:0]		wr_cnt;     //记录一次突发传输16个128bit数据
reg [7:0]       count_5;    //记录循环5次，一组（5*128个16bit）参考、测量、密度1、密度2、密度3数据上传。
reg [31:0]      count_ddr3;//记录上位机需要存储多少us
/*
wire           rden_ddr3;
wire [127:0]  data_ddr3;
wire [7:0]    rd_size_ddr3;

reg  [127:0]  wr_data_ddr;
reg           wr_en_ddr ;
wire [7:0]  wr_size_ddr;
*/

//reg [29:0] rd_addr;
reg [7:0]  rd_cnt;
reg        m_axi_arvalid_r;
reg        m_axi_rready_r;

reg read_ddr_q1, read_ddr_q2, read_ddr_q3;
reg read_begin;

//assign m_axi_araddr  = rd_addr;
assign m_axi_arvalid = m_axi_arvalid_r;
assign m_axi_rready  = m_axi_rready_r;

always @(posedge ui_clk or negedge rst_n)
 begin
 if(!rst_n)begin

										ddr3_status   <=    ddr3_idle;
 	       end
 else      begin
             case  (ddr3_status)
                //ddr3_idle:             ddr3_status    <=    (init_calib_complete_0)?ddr3_wr_wait0:ddr3_idle;
				//存参考信号，存测量信号,存第一个密度信息,存第二个密度信息,存第三个密度信息
				//一次存128个16bit数据，循环5次才能存1组原始和相位数据，一组时间为：12.5M采样率，稍微大于1us，1.024us;
				ddr3_idle:
    				if(read_begin && init_calib_complete_0)
        				ddr3_status <= ddr3_rd_address;
    				else if(init_calib_complete_0)
						ddr3_status <= ddr3_wr_wait0;
					else
						ddr3_status <= ddr3_idle;

				ddr3_wr_wait0:         ddr3_status    <=    (rd_size_ddr3>=8'd16)?ddr3_wr_address:ddr3_wr_wait0;

				ddr3_wr_address:       ddr3_status    <=    (m_axi_awvalid&&m_axi_awready)?ddr3_wr_data:ddr3_wr_address;
				ddr3_wr_data:          ddr3_status    <=    (m_axi_wlast && m_axi_wready)?ddr3_wr_response:ddr3_wr_data;
				ddr3_wr_response:      ddr3_status    <=    (m_axi_bvalid&&m_axi_bready)?ddr3_wr_wait1:ddr3_wr_response;
				//这个状态计循环次数count_5+1==5?
				ddr3_wr_wait1:        ddr3_status    <=   ddr3_wr_wait2;
                //判断循环多少次，count_ddr3+1==count_ddr3_PC?
				ddr3_wr_wait2:        ddr3_status    <=   (count_5==8'd5)?ddr3_wr_wait3:ddr3_wr_wait0;//这个状态计循环次数
				//count_ddr3_PC上位机下发的，以us为单位 ddr3_wr_wait3状态count_5需要清0；
				ddr3_wr_wait3:         ddr3_status    <=   ddr3_wr_wait4;
				ddr3_wr_wait4:        ddr3_status    <=   (count_ddr3==count_ddr3_PC)?ddr3_wr_end:ddr3_wr_wait0;
		        ddr3_wr_end:      ddr3_status <= ddr3_idle;

		        ddr3_rd_address:	ddr3_status <= (m_axi_arvalid && m_axi_arready)?ddr3_rd_data:ddr3_rd_address;
				ddr3_rd_data:		ddr3_status <= (m_axi_rlast && m_axi_rvalid && m_axi_rready)?ddr3_rd_end:ddr3_rd_data;
				ddr3_rd_end:		ddr3_status <= ddr3_idle;


             default :                 ddr3_status   <=    ddr3_idle;
             endcase
           end
 end
//写地址，通过控制m_axi_awvalid&&m_axi_awready控制写的次数，写0~15次，每次地址增加256，256个8bit
//记录一次突发传输写的128bit数据次数，应该写0~15，16次
// FIFO 数据寄存器，用于处理1周期延迟
assign  m_axi_wdata = data_ddr3;    //默认s_data_tready_R一直是高的，需要仿真看看
//assign  m_axi_wdata = 128'h0102_0304_0506_0708_0708_0506_0304_0201;//for test
assign rden_ddr3 = m_axi_wvalid && m_axi_wready;
assign m_axi_wlast = m_axi_wvalid && (wr_cnt == m_axi_awlen);

reg fifo_data_valid ;

always @(posedge ui_clk or negedge rst_n)
 begin
    if(!rst_n)begin
                     wr_cnt        <=8'h00;   //记录一次突发传输16个128bit数据
					 count_5       <=8'h00;  //记录循环5次，一组（5*128个16bit）参考、测量、密度1、密度2、密度3数据上传。
					 count_ddr3    <=32'h00;    //记录上位机需要存储多少us
			         m_axi_awvalid <=1'b0; //写地址有效信号标志
			         m_axi_wvalid  <=1'b0; //写数据有效信号标志
			         m_axi_bready  <=1'b0;   //写响应准备信号标志
			         m_axi_awaddr  <=30'd0;  //清地址
			         //m_axi_araddr  <=30'd0;
			         rd_cnt        <=8'd0;
           end
    else
	begin
	case(ddr3_status)
          ddr3_idle:   begin
                     wr_cnt        <=8'h00;   //记录一次突发传输16个128bit数据
					 count_5       <=8'h00;  //记录循环5次，一组（5*128个16bit）参考、测量、密度1、密度2、密度3数据上传。
					 count_ddr3    <=32'h00;    //记录上位机需要存储多少us
			         m_axi_awvalid <=1'b0; //写地址有效信号标志
			         m_axi_wvalid  <=1'b0; //写数据有效信号标志
			         m_axi_bready  <=1'b0;   //写响应准备信号标志
					 //m_axi_awaddr  <=30'd0;  //清地址
                       end
		ddr3_wr_wait0:  begin  //这里不能清地址
                     wr_cnt        <=8'h00;   //记录一次突发传输16个128bit数据
			         m_axi_awvalid <=1'b0; //写地址有效信号标志
			         m_axi_wvalid  <=1'b0; //写数据有效信号标志
			         m_axi_bready  <=1'b0;   //写响应准备信号标志
                       end
         ddr3_wr_address: begin
		                       //同时有效，说明地址写入成功，可以撤销m_axi_awvalid；
		                      m_axi_awvalid<=(m_axi_awvalid&&m_axi_awready)?1'b0:1'b1;
							  //需要仿真看下第一次是否写入的地址30'd0；
							  m_axi_awaddr <=(m_axi_awvalid&&m_axi_awready)?m_axi_awaddr+30'd256:m_axi_awaddr;//(m_axi_awlen + 1)*2^m_axi_awsize
		                 //(15+1)*2^4=256
		                    end
         ddr3_wr_data: begin
                    m_axi_wvalid <= !(m_axi_wlast && m_axi_wready);
                    if (m_axi_wvalid && m_axi_wready)
                        wr_cnt <= wr_cnt + 1'b1;
                end
                ddr3_wr_response: begin
						     wr_cnt        <=  8'h00;
							 m_axi_wvalid  <=  1'b0; //写数据有效信号标志
							 m_axi_bready  <=  (m_axi_bvalid&&m_axi_bready)?1'b0:1'b1;
			                 end
         ddr3_wr_wait1: begin
					        count_5       <= count_5+1;//记录循环5次，一组（5*128个16bit）参考、测量、密度1、密度2、密度3数据上传。
		                  end

         ddr3_wr_wait3:begin
                           count_5       <= 8'h00;  //需要清0；
                           count_ddr3    <= count_ddr3+1;    //记录上位机需要存储多少us
						  end
         ddr3_wr_end: begin
						 count_ddr3 <= 32'h0;
					     end
	      default:begin
                    end
	    endcase
   end
 end

always @(posedge ui_clk or negedge rst_n) begin
    if(!rst_n) begin
        m_axi_arvalid_r <= 0;
        m_axi_rready_r  <= 0;
        //m_axi_araddr    <= 0;
        rd_cnt          <= 0;
    end else begin
        case(ddr3_status)

        // 发地址
        ddr3_rd_address: begin
        	m_axi_arvalid_r<=(m_axi_arvalid_r&&m_axi_arready)?1'b0:1'b1;
			m_axi_araddr <=(m_axi_arvalid_r&&m_axi_arready)?m_axi_awaddr:m_axi_araddr;
        end

        // 收数据（重点）
        ddr3_rd_data: begin
			m_axi_rready_r <= 1;
            if(m_axi_rvalid && m_axi_rready_r)
                rd_cnt <= rd_cnt + 1;

            if(m_axi_rlast) begin
                m_axi_rready_r <= 0;
                rd_cnt <= 0;
            end
        end

        ddr3_rd_end: begin
            m_axi_rready_r  <= 0;
            m_axi_arvalid_r <= 0;
        end

        default: begin
            m_axi_arvalid_r <= 0;
            m_axi_rready_r  <= 0;
        end

        endcase
    end
end

always @(posedge ui_clk or negedge rst_n) begin
    if(!rst_n) begin
        read_ddr_q1 <= 0;
        read_ddr_q2 <= 0;
        read_ddr_q3 <= 0;
    end else begin
        read_ddr_q1 <= read_ddr;   // 外部触发信号（你要加输入）
        read_ddr_q2 <= read_ddr_q1;
        read_ddr_q3 <= read_ddr_q2;
    end
end

always @(posedge ui_clk or negedge rst_n) begin
    if(!rst_n)
        read_begin <= 0;
    else if(read_ddr_q2 && !read_ddr_q3)
        read_begin <= 1;
    else if(m_axi_arvalid && m_axi_arready)
        read_begin <= 0;
end

endmodule
