`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/03/28 16:17
// Design Name: dbg
// Module Name: axi_ddr_dbg
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:

module axi_ddr_dbg(

input 						ui_clk		,  //ui_clk，目前为400Mhz/4=100Mhz，DDR核输出
(*MARK_DEBUG="true"*)input 						rst_n	,  //~ui_clk_sync_rst；DDR核输出
(*MARK_DEBUG="true"*)input       [31:0]          count_ddr3_PC,//上位机下发的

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
(*MARK_DEBUG="true"*)output     				    m_axi_wlast      ,             
(*MARK_DEBUG="true"*)output reg 					m_axi_wvalid     ,             
(*MARK_DEBUG="true"*)input 						    m_axi_wready     , 

//AXI的写响应通道                     
input 		                        [3:0]			m_axi_bid        ,   //写响应事务 ID=m_axi_awid  Slave → Master       
input 		                        [1:0]			m_axi_bresp      ,   //写响应状态 	00 (OKAY)：正常完成  Slave → Master     
input 						    m_axi_bvalid     ,   //写响应有效标志  Slave → Master       
output  reg 				    m_axi_bready     ,   //接收响应就绪标志Master → Slave




//PXIE不使用，网口使用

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
output  	    [29:0]			m_axi_araddr     ,   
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
(*MARK_DEBUG="true"*)output        rden_ddr3,
input [127:0]  data_ddr3,
(*MARK_DEBUG="true"*)input [7:0]    rd_size_ddr3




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

assign   m_axi_araddr     =     30'd0;
assign   m_axi_arvalid    =     1'd0;
assign   m_axi_rready     =     1'd0;






(*MARK_DEBUG="true"*)reg [7:0]   ddr3_status;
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
always @(posedge ui_clk or negedge rst_n)
 begin
 if(!rst_n)begin
                                    	
										ddr3_status   <=    ddr3_idle;
 	       end
 else      begin
             case  (ddr3_status)
                ddr3_idle:             ddr3_status    <=    (init_calib_complete_0)?ddr3_wr_wait0:ddr3_idle; 
				//存参考信号，存测量信号,存第一个密度信息,存第二个密度信息,存第三个密度信息
				//一次存128个16bit数据，循环5次才能存1组原始和相位数据，一组时间为：12.5M采样率，稍微大于1us，1.024us;
				ddr3_wr_wait0:         ddr3_status    <=    (rd_size_ddr3>=8'd16)?ddr3_wr_address:ddr3_wr_wait0;
				
				ddr3_wr_address:       ddr3_status    <=    (m_axi_awvalid&&m_axi_awready)?ddr3_wr_data:ddr3_wr_address;
				ddr3_wr_data:          ddr3_status    <=    (m_axi_wlast)?ddr3_wr_response:ddr3_wr_data;
				ddr3_wr_response:      ddr3_status    <=    (m_axi_bvalid&&m_axi_bready)?ddr3_wr_wait1:ddr3_wr_response;
				//这个状态计循环次数count_5+1==5?
				ddr3_wr_wait1:        ddr3_status    <=   ddr3_wr_wait2;				
                //判断循环多少次，count_ddr3+1==count_ddr3_PC?
				ddr3_wr_wait2:        ddr3_status    <=   (count_5==8'd5)?ddr3_wr_wait3:ddr3_wr_wait0;//这个状态计循环次数
				//count_ddr3_PC上位机下发的，以us为单位 ddr3_wr_wait3状态count_5需要清0；
				ddr3_wr_wait3:         ddr3_status    <=   ddr3_wr_wait4;	
				ddr3_wr_wait4:        ddr3_status    <=   (count_ddr3==count_ddr3_PC)?ddr3_wr_end:ddr3_wr_wait0;
		        ddr3_wr_end:           ddr3_status    <=   ddr3_wr_end;   

 
             default :                 ddr3_status   <=    ddr3_idle;
             endcase
           end		    
 end



//写地址，通过控制m_axi_awvalid&&m_axi_awready控制写的次数，写0~15次，每次地址增加256，256个8bit


//记录一次突发传输写的128bit数据次数，应该写0~15，16次

// FIFO 数据寄存器，用于处理1周期延迟
assign  m_axi_wdata = data_ddr3;    //默认s_data_tready_R一直是高的，需要仿真看看
//assign  m_axi_wdata = 128'h0102_0304_0506_0708_0708_0506_0304_0201;//for test


assign  rden_ddr3    = ((ddr3_status == ddr3_wr_data)&&(!m_axi_wlast))?m_axi_wready:1'b0;
assign  m_axi_wlast  = ((ddr3_status == ddr3_wr_data)&&(wr_cnt==m_axi_awlen+1)&&m_axi_wready&&m_axi_wready)?1'b1:1'b0;  //需要仿真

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
					 
					 m_axi_awaddr  <=30'd0;  //清地址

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
         ddr3_wr_data:   		
		      begin
			              
			               
						   begin
                           if(m_axi_wready)
						       m_axi_wvalid           <=   (m_axi_wlast)?1'b0:1'b1 ;  //需要仿真
						   else 
							   m_axi_wvalid           <=   m_axi_wvalid;//防止最开始m_axi_wready无效，此时m_axi_wvalid不能拉高，否正多写一个数据
						   end 
							
										
                             /////////////////////////////////////////////////////////
                             begin
                               if(m_axi_wready )
							       wr_cnt <= wr_cnt+1'b1;
							   else
							     wr_cnt <= wr_cnt;
							 end
			  
			  
			  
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



///test ddr3_AXI

/*
always @(posedge ui_clk or negedge rst_n)
 begin
 if(!rst_n)begin
                                    	
										wr_data_ddr   <=   128'd0;
										wr_en_ddr     <=   1'b0;
 	       end
 else      begin
               wr_data_ddr    <=  (wr_size_ddr<=8'd100)?wr_data_ddr+1:wr_data_ddr;
               wr_en_ddr      <=  (wr_size_ddr<=8'd100)?1'b1:1'b0;
            

           end
end          


fifo_128in128out  fifo_128in128out_0(
  .rst             (rst_fifo        ), //***active High, 1  to  0;每次工作后先复位下
  .wr_clk          (ui_clk          ),  
  .rd_clk          (ui_clk          ),  //ddr3的时钟读 
  .din             (wr_data_ddr     ),
  .wr_en           (wr_en_ddr       ),
  .rd_en           (rden_ddr3       ),
  .dout            (data_ddr3     ),
  .full            (                ),
  .empty           (                ),
  .rd_data_count   (rd_size_ddr3     ), //开个256空间
  .wr_data_count   (wr_size_ddr     )
);
*/


















/*
always@(*)begin
	case(cur_state)																									
		idle:begin				
			//if(w_rd_data_count>=5'd17&&ddr_sample_en)					
			if(w_rd_data_count>=5'd17 )
				next_state = wr_address;
			else if (read_begin)
				next_state = rd_address;
			else 
				next_state = idle;		
		end					
	
        rd_address:begin	
		    if(flag_pluse)
		       next_state = idle;   
			else if(m_axi_arvalid&&m_axi_arready)
				next_state = rd_data;
			else 
				next_state = rd_address;
				end
		rd_data:begin
			if(m_axi_rlast==1'b1&&rd_cnt==5'd15)//16bit
				next_state = idle;		
			else                        
				next_state = rd_data;  
				end
		
		default:begin				
			//if(w_rd_data_count>=5'd17&&ddr_sample_en)		
			if(w_rd_data_count>=5'd17)				
				next_state = wr_address;
			else if (read_begin)
				next_state = rd_address;
			else 
				next_state = idle;		
		end
	endcase
end











ddr_rd_fifo rd_fifo (
  //.srst(~rst_n),
  .srst(fifo_reset),                      // input wire rst
  .clk(clk),                // input wire wr_clk
  .din(m_axi_rdata),                      // input wire [127 : 0] din
  .wr_en(m_axi_rvalid ),                  // input wire wr_en
  .rd_en(fifo_1_rd_en && fifo_1_data_count > 14'd0),                  // input wire rd_en
  .dout(channel_1_data),                    // output wire [15 : 0] dout
  .full(full_rd),                    // output wire full
  .empty(empty_rd),                  // output wire empty
  .rd_data_count(fifo_1_data_count),  // output wire [13 : 0] rd_data_count
  .wr_data_count(r_wr_data_count)  // output wire [10 : 0] wr_data_count

);



			
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)
		cur_state <= idle;				//????????��???
	else
		cur_state <= next_state;		//????��?????????
end




	
reg read_ddr_q1;
reg read_ddr_q2;
reg read_ddr_q3;
always@(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)
    begin
        read_ddr_q1 <= 'd0;
        read_ddr_q2 <= 'd0;
        read_ddr_q3 <= 'd0;
    end
    else
    begin
        read_ddr_q1 <= read_ddr;
        read_ddr_q2 <= read_ddr_q1;
        read_ddr_q3 <= read_ddr_q2;
    end
end
always@(posedge clk or negedge rst_n)begin
	if(rst_n == 1'b0)
		read_begin <= 1'b0;
	else if(flag_pluse)
	    read_begin <= 1'b0;
//	else if(ddr_sample_en_d1&&~ddr_sample_en)      //???��?��??
//		read_begin <= 1'b1;
    else if(read_ddr_q2&&~read_ddr_q3)      //???��????
		read_begin <= 1'b1;
end

 
always@(posedge clk or negedge rst_n)begin
	if (~rst_n)
		m_axi_arvalid<=1'b0;
	else if(m_axi_arvalid&&m_axi_arready)
		m_axi_arvalid<=1'b0;	
	else if(cur_state==rd_address&&r_wr_data_count<10'd900)
		m_axi_arvalid<=1'b1;
	else 
		m_axi_arvalid<=1'b0;
end	
	
	
always@(posedge clk or negedge rst_n)begin
	if (~rst_n)
		m_axi_araddr<=1'b0;
//	else if(pluse)
//	   m_axi_araddr <= 1'b0;
	else if(read_ddr_q2&&~read_ddr_q3)  
	   m_axi_araddr <= 1'b0;
	else if(m_axi_arvalid&&m_axi_arready)
		m_axi_araddr<=m_axi_araddr+10'd256;
	else 
		m_axi_araddr<=m_axi_araddr;
end		
		
		
always@(posedge clk or negedge rst_n)begin
	if (~rst_n)
		rd_cnt<=1'b0;
	else if(m_axi_rlast)
		rd_cnt<=1'b0;
	else if(m_axi_rvalid&&m_axi_rready)
		rd_cnt<=rd_cnt+1'b1;
end		
	
	
always@(posedge clk or negedge rst_n)begin
	if (~rst_n)
		m_axi_rready<=1'b0;
	else if(cur_state==rd_data)
		m_axi_rready<=1'b1;
	else 
		m_axi_rready<=1'b0;
end
*/





	
endmodule 
	
	
	
