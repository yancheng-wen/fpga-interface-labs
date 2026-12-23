///////////////////////////////////////////////////////////////////////////////////////////////////
// Company: <Name>
//
// File: uart_tx.v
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

//UART_TX
module uart_tx(
	input        i_clk,
	input        i_rst_n,
	input [7:0]  i_tx_data,
	input        i_tx_data_valid,
	input ParityCheck_Mode,
	input [2:0]  i_Baud_sel,

	output reg o_tx_data_ready,
	output  o_tx_pin

	);

	reg [15:0] baud_cnt;
	reg [3:0]  bit_cnt;
	reg [7:0]  tx_data_latch;

	reg [2:0]  State;
	reg [2:0]  Next_state;
	reg        tx_reg;

	reg odd;
	reg even;
	reg [15:0] BAUD_NUM;

	assign o_tx_pin=tx_reg;


	localparam IDLE=1;
	localparam START=2;
	localparam SEND_BYTE=3;
	localparam STOP=4;
	//localparam TRANS_DATA=4;

	parameter CLK_FRE=200_000_000;  //200Mhz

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


	reg [23:0] timeout_cnt;
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			timeout_cnt<=24'd0;
		end
		else if(State==IDLE) begin
			timeout_cnt<=24'h0;
		end
		else if(timeout_cnt==24'hffffff)begin   //600ms
			timeout_cnt<=24'hffffff;
		end
		else begin
			timeout_cnt<=timeout_cnt+1'b1;
		end
	end

	always@(posedge i_clk or negedge i_rst_n) begin
		if(~i_rst_n) begin
			State <= IDLE;
		end
		else begin
			State <= Next_state;
		end
	end

	always@(*)
	begin
		case(State)
			IDLE:
				if(i_tx_data_valid == 1'b1) begin
					Next_state <= START;
				end
				else begin
					Next_state <= IDLE;
				end
			START:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state <= IDLE;
				end
				else if(baud_cnt == BAUD_NUM - 1) begin
					Next_state <= SEND_BYTE;
				end
				else begin
					Next_state <= START;
				end
			end
			SEND_BYTE:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state <= IDLE;
				end
				else if(baud_cnt == BAUD_NUM - 1  && bit_cnt == 4'd8) begin
					Next_state <= STOP;
				end
				else begin
					Next_state <= SEND_BYTE;
				end
			end
			STOP:
			begin
				if(timeout_cnt==24'hffffff)begin
					Next_state <= IDLE;
				end
				else if(baud_cnt == 2*BAUD_NUM- 1) begin
					Next_state <= IDLE;
				end
				else begin
					Next_state <= STOP;
				end
			end

			default:
				Next_state <= IDLE;
		endcase
	end

	//o_tx_data_ready
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n)
			begin
				o_tx_data_ready <= 1'b0;
			end
		else if(State == IDLE) begin
			if(i_tx_data_valid == 1'b1) begin
				o_tx_data_ready <= 1'b0;
			end
			else begin
				o_tx_data_ready <= 1'b1;
			end
		end
		else if(State == STOP && baud_cnt == 2*BAUD_NUM- 1) begin
				o_tx_data_ready <= 1'b1;
		end
		else begin
			o_tx_data_ready<=o_tx_data_ready;
		end
	end

	//tx_data_latch
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n )
		begin
			tx_data_latch <= 8'd0;
		end
		else if(State == IDLE && i_tx_data_valid == 1'b1) begin
			tx_data_latch <= i_tx_data;
		end
		else begin
			tx_data_latch<=tx_data_latch;
		end
	end

	//bit_cnt
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n ) begin
			bit_cnt <= 3'd0;
		end
		else if(timeout_cnt==24'hffffff)begin
			bit_cnt <= 3'd0;
		end
		else if(State == SEND_BYTE) begin
			if(baud_cnt == BAUD_NUM- 1) begin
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
		if(~i_rst_n ) begin
			baud_cnt <= 16'd0;
		end
		else if(timeout_cnt==24'hffffff)begin
			baud_cnt <= 16'd0;
		end
		else if((State == SEND_BYTE && baud_cnt == BAUD_NUM- 1) || Next_state != State) begin
			baud_cnt <= 16'd0;
		end
		else begin
			baud_cnt <= baud_cnt + 16'd1;
		end
	end

	//odd;even
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n) begin
			odd <= 1'b0;
			even <= 1'b0;
		end
		else if(timeout_cnt==24'hffffff)begin
			odd <= 1'b0;
			even <= 1'b0;
		end
		else if (i_tx_data_valid) begin
            odd  <= ~^i_tx_data;
            even <=  ^i_tx_data;
        end
        else begin
			odd<=odd;
			even<=even;
		end
	end





	//rx_reg
	always@(posedge i_clk or negedge i_rst_n)
	begin
		if(~i_rst_n)begin
			tx_reg <= 1'b1;
		end
		else
		begin
			case(State)
				IDLE,STOP:
					tx_reg <= 1'b1;
				START:
					tx_reg <= 1'b0;
				SEND_BYTE:
					if(bit_cnt<='d7) begin
						tx_reg <= tx_data_latch[bit_cnt];
					end
					else if(bit_cnt=='d8&&ParityCheck_Mode==0)
						tx_reg <= even;
					else if(bit_cnt=='d8&&ParityCheck_Mode==1)
						tx_reg <= odd;
				default:
					tx_reg <= 1'b1;
			endcase
		end
	end

	endmodule
