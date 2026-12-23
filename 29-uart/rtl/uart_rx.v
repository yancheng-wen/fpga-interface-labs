///////////////////////////////////////////////////////////////////////////////////////////////////
// Company: <Name>
//
// File: uart_rx.v
// File history:
//      <Revision number>: <Date>: <Comments>
//      <Revision number>: <Date>: <Comments>
//      <Revision number>: <Date>: <Comments>
//
// Description:
//
// <Description here>
//
// Targeted device: <Family::ProASIC3> <Die::A3P1000> <Package::484 FBGA>
// Author: <Name>
//
///////////////////////////////////////////////////////////////////////////////////////////////////

//`timescale <time_units> / <precision>

//UART_RX
module 	uart_rx(
	input i_clk,
	input i_rst_n,
	input i_rx_pin,
	input i_rx_ready,
	input ParityCheck_Mode,  //0:even; 1:odd
	input [2:0] i_Baud_sel,

	output reg [7:0]o_rx_data,
	output reg o_rx_data_val

	);

	reg [15:0] baud_cnt;
	reg [3:0] bit_cnt;
	reg [7:0] rx_data;

	reg [2:0] State;
	reg [2:0] Next_state;
	reg rx_pin0;
	reg rx_pin1;
	wire rx_negedge;
	reg [15:0] BAUD_NUM;
	reg parity_bit;
	reg [3:0] parity_cnt;



	parameter CLK_FRE=200_000_000;  //200Mhz

	localparam IDLE=1;
	localparam START=2;
	localparam REC_BYTE=3;
	//localparam PARITY_CHECK=6;  //parity check
	localparam STOP=4;
	localparam DATA=5;
	//localparam TRANS_DATA=4;

	parameter BAUD_9600=CLK_FRE/9600,
			  BAUD_19200=CLK_FRE/19200,
			  BAUD_38400=CLK_FRE/38400,
			  BAUD_57600=CLK_FRE/57600,
			  BAUD_115200=CLK_FRE/115200,
			  BAUD_512000=CLK_FRE/512000,
			  BAUD_1000000=CLK_FRE/1000000;


	always@(*) begin
		case(i_Baud_sel)
			3'd0:BAUD_NUM=BAUD_9600;//CLK_FRE/9600;
			3'd1:BAUD_NUM=BAUD_19200;//CLK_FRE/19200;
			3'd2:BAUD_NUM=BAUD_38400;//CLK_FRE/38400;
			3'd3:BAUD_NUM=BAUD_57600;//CLK_FRE/57600;
			3'd4:BAUD_NUM=BAUD_115200;//CLK_FRE/115200;
			3'd5:BAUD_NUM=BAUD_512000;//CLK_FRE/500000;
			3'd6:BAUD_NUM=BAUD_1000000;//CLK_FRE/1000000;

			default:BAUD_NUM=BAUD_115200;//CLK_FRE/115200;
		endcase
	end

	always@(posedge i_clk or negedge i_rst_n) begin
		if(~i_rst_n) begin
			rx_pin0<=1'b0;
			rx_pin1<=1'b0;
		end
		else begin
			rx_pin0<=i_rx_pin;
			rx_pin1<=rx_pin0;
		end
	end

	assign rx_negedge=rx_pin1&&~rx_pin0;

	reg [23:0] timeout_cnt;
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			timeout_cnt<=24'd0;
		end
		else if(State==IDLE) begin
			timeout_cnt<=24'h0;
		end
		else if(timeout_cnt==24'hffffff)begin  //600ms
			timeout_cnt<=24'hffffff;
		end

		else begin
			timeout_cnt<=timeout_cnt+1'b1;
		end
	end

	always@(posedge i_clk or negedge i_rst_n) begin
		if(~i_rst_n) begin
			State<=IDLE;
		end
		else begin
			State<=Next_state;
		end
	end

	always@(*) begin
		case(State)
			IDLE:
			begin
				if(rx_negedge) begin
					Next_state<=START;
				end
				else begin
					Next_state<=IDLE;
				end
			end

			START:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state<=IDLE;
				end
				else if(baud_cnt==BAUD_NUM/2-1) begin
					if(rx_pin1 == 1'b0)   // 再确认一次
        				Next_state<=REC_BYTE;
    				else
        				Next_state<=IDLE; // 抖动或误触发
				end
				else begin
					Next_state<=START;
				end
			end


			REC_BYTE:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state<=IDLE;
				end
				else if((baud_cnt==BAUD_NUM-1)&&(bit_cnt==4'd8)) begin
					Next_state<=STOP;
				end
				else begin
					Next_state<=REC_BYTE;
				end
			end
			//PARITY_CHECK:if(baud_cnt==BAUD_NUM-1) begin
					//Next_state<=STOP;
				//end
				//else begin
					//Next_state<=PARITY_CHECK;
				//end

			STOP:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state<=IDLE;
				end
				else if(baud_cnt==BAUD_NUM-1) begin
					Next_state<=DATA;
				end
				else begin
					Next_state<=STOP;
				end
			end

			DATA:
			begin
				if(i_rx_ready)    //data receive complete
					Next_state <= IDLE;
				else
					Next_state <= DATA;
			end
			default: begin
					Next_state<=IDLE;
				end
		endcase
	end



	//bit_cnt
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
				bit_cnt <= 3'd0;
		end
		else if(State == REC_BYTE) begin
			if(baud_cnt == BAUD_NUM - 1) begin
				bit_cnt <= bit_cnt + 3'd1;
			end
			else begin
				bit_cnt <= bit_cnt;
			end
		end
		else begin
			bit_cnt <= 3'd0;
		end
	end

	//baud_cnt
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			baud_cnt <= 16'd0;
		end
		else if ((State == IDLE && rx_negedge) || (State == START && Next_state == REC_BYTE)) begin
        	baud_cnt <= 16'd0;
        end
		else if(timeout_cnt==24'hffffff)begin
			baud_cnt <= 16'd0;
		end
		else if(State == REC_BYTE && baud_cnt == BAUD_NUM - 1) begin
			baud_cnt <= 16'd0;
		end
		else if(State == STOP && baud_cnt == BAUD_NUM - 1)begin
        	baud_cnt <= 16'd0;
        end
		else begin
			baud_cnt <= baud_cnt + 16'd1;
		end
	end

	//receive serial data bit data
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			rx_data <= 8'd0;
		end
		else if(timeout_cnt==24'hffffff)begin
			rx_data <= 8'd0;
		end
		else if(State == REC_BYTE && baud_cnt == BAUD_NUM - 1) begin
			if (bit_cnt < 8) rx_data[bit_cnt] <= rx_pin1;
		end
		else begin
			rx_data <= rx_data;
		end
	end

	//parity_cnt;
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			parity_cnt <= 4'd0;
		end
		else if(timeout_cnt==24'hffffff)begin
			parity_cnt <= 4'd0;
		end
		else if(State == REC_BYTE && baud_cnt == BAUD_NUM - 1&&bit_cnt<=7) begin
			parity_cnt<=parity_cnt+rx_pin1;
		end
		else if(State == IDLE) begin
			parity_cnt<=4'd0;
		end
		else  begin
			parity_cnt<=parity_cnt;
		end
	end

	//parity_bit
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			parity_bit <= 1'd0;
		end
		else if(timeout_cnt==24'hffffff)begin
			parity_bit <= 1'd0;
		end
		else if(State == REC_BYTE && baud_cnt == BAUD_NUM - 1&& bit_cnt=='d8) begin
			parity_bit <= rx_pin1;
		end
		else if(State == IDLE ) begin
			parity_bit <=1 'd0;
		end
		else begin
			parity_bit<=parity_bit;
		end
	end


	wire  a;
	wire  b;
	assign  a=parity_cnt%2;
	assign  b=parity_bit;
	//o_rx_data
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n ) begin
			o_rx_data <= 8'd0;
			o_rx_data_val<= 1'b0;
		end
		else if(State == STOP && Next_state == DATA && rx_pin1) begin
			if(ParityCheck_Mode==0 && a==b) begin
				o_rx_data <= rx_data;
				o_rx_data_val <= 1'b1;
			end
			else if(ParityCheck_Mode==1 && a==~b) begin
				o_rx_data <= rx_data;
				o_rx_data_val <= 1'b1;
			end

		end
		else if(State == DATA && i_rx_ready)begin
        	o_rx_data_val <= 1'b0;
        	o_rx_data <= o_rx_data;
		end
		else  begin
			o_rx_data <= o_rx_data;
			o_rx_data_val <= 1'b0;
		end
	end

	endmodule
