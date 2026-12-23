//////////////////////////////////////////////////////////////////////////////////
//                                                                              //
//                                                                              //
//  Author: lhj                                                                 //
//                                                                              //
//          ALINX(shanghai) Technology Co.,Ltd                                  //
//          heijin                                                              //
//     WEB: http://www.alinx.cn/                                                //
//     BBS: http://www.heijin.org/                                              //
//                                                                              //
//////////////////////////////////////////////////////////////////////////////////
//                                                                              //
// Copyright (c) 2017,ALINX(shanghai) Technology Co.,Ltd                        //
//                    All rights reserved                                       //
//                                                                              //
// This source file may be used and distributed without restriction provided    //
// that this copyright statement is not removed from the file and that any      //
// derivative work contains the original copyright notice and the associated    //
// disclaimer.                                                                  //
//                                                                              //
//////////////////////////////////////////////////////////////////////////////////

//================================================================================
//  Revision History:
//  Date          By            Revision    Change Description
//--------------------------------------------------------------------------------
//2018/1/3                    1.0          Original
//*******************************************************************************/
module uart_test
(
input                           sys_clk_p,         //system clock positive
input                           sys_clk_n,         //system clock negative
input                           rst_n,             //reset ,low active
input                           uart_rx,           //fpga receive data
output                          uart_tx            //fpga send data
);

// 状态定义
localparam                       IDLE   = 2'b00;    // 空闲态
localparam                       RECV   = 2'b01;    // 接收数据态
localparam                       SEND   = 2'b10;    // 发送数据态

reg[1:0]                         state;             // 状态机寄存器
reg[1:0]                         next_state;        // 下一状态

reg[7:0]                         tx_data;          //sending data
reg                              tx_data_valid;    //sending data valid
wire                             tx_data_ready;    //singal for sending data

wire[7:0]                        rx_data;          //receiving data
wire                             rx_data_valid;    // receiving data valid
wire                             rx_data_ready;    // singal for receiving data

reg[7:0]                         data_buffer;
reg                              data_valid;        // 缓冲区数据有效

wire [2:0] i_Baud_sel;
wire ParityCheck_Mode;
assign ParityCheck_Mode = 1'd1;
assign i_Baud_sel = 3'd4;//115200
assign rx_data_ready = 1'b1;

wire                             sys_clk;          //single end clock
IBUFDS sys_clk_ibufgds
(
.O                      (sys_clk                  ),
.I                      (sys_clk_p                ),
.IB                     (sys_clk_n                )
);

// 关键修复：当rx_data_valid有效时，立即将数据存入缓冲区
reg tx_data_ready_d1; // 新增：tx_ready打拍
always@(posedge sys_clk or negedge rst_n) begin
    if(~rst_n) tx_data_ready_d1 <= 1'b0;
    else tx_data_ready_d1 <= tx_data_ready;
end

always@(posedge sys_clk or negedge rst_n) begin
    if(~rst_n) begin
        data_buffer <= 8'd0;
        data_valid <= 1'b0;
    end else if(rx_data_valid) begin
        data_buffer <= rx_data;
        data_valid <= 1'b1;
    end else if(data_valid && tx_data_ready_d1) begin // 用打拍后的信号清0
        data_valid <= 1'b0;
    end
end

// 状态机时序逻辑
always@(posedge sys_clk or negedge rst_n) begin
    if(~rst_n) begin
        state <= IDLE;
    end else begin
        state <= next_state;
    end
end

// 状态机组合逻辑
always@(*) begin
    case(state)
        IDLE: begin
            if(data_valid) begin          // 缓冲区有数据，进入发送态
                next_state = SEND;
            end else begin
                next_state = IDLE;
            end
        end
        SEND: begin
            if(tx_data_valid && tx_data_ready) begin // 发送完成，回到空闲
                next_state = IDLE;
            end else begin
                next_state = SEND;
            end
        end
        default: next_state = IDLE;
    endcase
end

// 状态机动作逻辑
always@(posedge sys_clk or negedge rst_n) begin
    if(~rst_n) begin
        tx_data <= 8'd0;
        tx_data_valid <= 1'b0;
    end else begin
        case(state)
            IDLE: begin
                tx_data_valid <= 1'b0;
                if(data_valid) begin
                    tx_data <= data_buffer; // 从缓冲区取数据
                    tx_data_valid <= 1'b1;  // 触发发送
                end
            end
            SEND: begin
                if(tx_data_valid && tx_data_ready) begin
                    tx_data_valid <= 1'b0; // 发送完成，拉低有效信号
                end
            end
        endcase
    end
end

uart_rx uart_rx_inst
(
	.i_clk				(sys_clk),
	.i_rst_n			(rst_n),
	.i_rx_pin			(uart_rx),
	.i_rx_ready			(rx_data_ready),
	.ParityCheck_Mode	(ParityCheck_Mode),  //0:even; 1:odd
	.i_Baud_sel			(i_Baud_sel),

	.o_rx_data			(rx_data),
	.o_rx_data_val		(rx_data_valid)
);

uart_tx uart_tx_inst
(
	.i_clk				(sys_clk),
	.i_rst_n			(rst_n),
	.i_tx_data			(tx_data),
	.i_tx_data_valid	(tx_data_valid),
	.ParityCheck_Mode	(ParityCheck_Mode),
	.i_Baud_sel			(i_Baud_sel),

	.o_tx_data_ready	(tx_data_ready),
	.o_tx_pin			(uart_tx)
);

ila_0 your_instance_name (
	.clk(sys_clk), // input wire clk
	.probe0(rx_data_valid), // input wire [0:0]  probe0
	.probe1(rx_data), // input wire [7:0]  probe1
	.probe2(uart_tx), // input wire [0:0]  probe2
	.probe3(tx_data) // input wire [7:0]  probe3
);

endmodule
