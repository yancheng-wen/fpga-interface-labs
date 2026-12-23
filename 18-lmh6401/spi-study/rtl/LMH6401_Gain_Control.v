`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 2025/12/22 16:19:36
// Design Name:
// Module Name: LMH6401_Gain_Control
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
module LMH6401_Gain_Control(
    input           clk_50MHz,      // FPGA系统时钟（可替换为其他频率）
    input           rst_n,          // 低电平复位
    //input [7:0]     target_gain_dB, // 目标增益（范围：8'd202=-6dB ~ 8'd26=26dB，用补码表示更直观）
    input           config_en,      // 配置使能（高电平触发一次配置）
    input           read_en,        // 读使能（1=读寄存器，0=写寄存器）
    input			change,
    output reg      spi_cs_n,       // SPI片选（低有效）
    output reg      spi_sclk,       // SPI时钟
    output reg      spi_sdi,        // SPI数据输入
    input           spi_sdo         // SPI数据输出（可选，读回验证用）
    //output reg [7:0]spi_rx_data     // 回读数据缓存（读操作有效）
);

reg spi_cs_n_r;//用于寄存片选信号下一时刻应该变化到的状态
reg [7:0]spi_rx_data;

reg [7:0]     target_gain_dB;

reg           change_r;          // 按键同步寄存器（消抖用）
reg           change_negedge;    // 按键下降沿标记（检测按下动作）

// 1. 按键同步（消除亚稳态）
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        change_r <= 1'b1; // 初始化为高电平（按键未按）
    end else begin
        change_r <= change;
    end
end

// 2. 检测按键下降沿（按下动作）
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        change_negedge <= 1'b0;
    end else begin
        // 当当前按键为低、前一拍为高，判定为按下（下降沿）
        change_negedge <= (change == 1'b0) && (change_r == 1'b1);
    end
end

////reg read_en;//读使能先一直置0，也就是先测试写，之后再改了测试
//always @(posedge clk_50MHz or negedge rst_n) begin
//    if(!rst_n) begin
//        target_gain_dB <= 8'd26; // 默认配置为26dB
//    end else begin
//        target_gain_dB <= 8'd26;
//    end
//end

always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        target_gain_dB <= 8'd26; // 默认配置为26dB（遍历起始值）
    end else if(change_negedge) begin // 每次按键按下，切换增益
        case(target_gain_dB)
            8'd26:  target_gain_dB <= 8'd25;
            8'd25:  target_gain_dB <= 8'd24;
            8'd24:  target_gain_dB <= 8'd23;
            8'd23:  target_gain_dB <= 8'd22;
            8'd22:  target_gain_dB <= 8'd21;
            8'd21:  target_gain_dB <= 8'd20;
            8'd20:  target_gain_dB <= 8'd19;
            8'd19:  target_gain_dB <= 8'd18;
            8'd18:  target_gain_dB <= 8'd17;
            8'd17:  target_gain_dB <= 8'd16;
            8'd16:  target_gain_dB <= 8'd15;
            8'd15:  target_gain_dB <= 8'd14;
            8'd14:  target_gain_dB <= 8'd13;
            8'd13:  target_gain_dB <= 8'd12;
            8'd12:  target_gain_dB <= 8'd11;
            8'd11:  target_gain_dB <= 8'd10;
            8'd10:  target_gain_dB <= 8'd9;
            8'd9:   target_gain_dB <= 8'd8;
            8'd8:   target_gain_dB <= 8'd7;
            8'd7:   target_gain_dB <= 8'd6;
            8'd6:   target_gain_dB <= 8'd5;
            8'd5:   target_gain_dB <= 8'd4;
            8'd4:   target_gain_dB <= 8'd3;
            8'd3:   target_gain_dB <= 8'd2;
            8'd2:   target_gain_dB <= 8'd1;
            8'd1:   target_gain_dB <= 8'd0;
            8'd0:   target_gain_dB <= 8'd250; // 0dB→-1dB
            8'd250: target_gain_dB <= 8'd249; // -1dB→-2dB
            8'd249: target_gain_dB <= 8'd248; // -2dB→-3dB
            8'd248: target_gain_dB <= 8'd247; // -3dB→-4dB
            8'd247: target_gain_dB <= 8'd246; // -4dB→-5dB
            8'd246: target_gain_dB <= 8'd245; // -5dB→-6dB
            8'd245: target_gain_dB <= 8'd26;  // -6dB→26dB（循环）
            default: target_gain_dB <= 8'd26;  // 异常时复位为起始值
        endcase
    end
end


// -------------------------- 第一步：SPI时钟分频（50MHz→10MHz，占空比50%）--------------------------
// 手册要求SCLK高/低电平≥10ns，10MHz时钟周期100ns，满足时序
reg [2:0] clk_div_cnt; // 分频计数器（50MHz/5=10MHz）
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        clk_div_cnt <= 3'd0;
        spi_sclk <= 1'b0; // 初始空闲低（CPOL=0）
    end else begin
        if(clk_div_cnt == 3'd4) begin
            clk_div_cnt <= 3'd0;
            spi_sclk <= ~spi_sclk;
        end else begin
            clk_div_cnt <= clk_div_cnt + 3'd1;
        end
    end
end
wire sclk_posedge = (clk_div_cnt == 3'd0) && (spi_sclk == 1'b0); // SCLK上升沿标记
wire sclk_negedge = (clk_div_cnt == 3'd0) && (spi_sclk == 1'b1); // SCLK下降沿标记

// -------------------------- 第二步：增益映射（目标dB→8位数据字节）--------------------------
reg [7:0] gain_data; // 8位数据字节（bit7=0，bit6=0，bit5~bit0=增益控制位）
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        gain_data <= 8'h20; // 默认-6dB（手册默认值）
    end else begin
        case(target_gain_dB)
            8'd26:  gain_data <= 8'h00; // 26dB → 衰减0dB → 000000
            8'd25:  gain_data <= 8'h01; // 25dB → 衰减1dB → 000001
            8'd24:  gain_data <= 8'h02; // 24dB → 衰减2dB → 000010
            8'd23:  gain_data <= 8'h03; // 23dB → 衰减3dB → 000011
            8'd22:  gain_data <= 8'h04; // 22dB → 衰减4dB → 000100
            8'd21:  gain_data <= 8'h05; // 21dB → 衰减5dB → 000101
            8'd20:  gain_data <= 8'h06; // 20dB → 衰减6dB → 000110
            8'd19:  gain_data <= 8'h07; // 19dB → 衰减7dB → 000111
            8'd18:  gain_data <= 8'h08; // 18dB → 衰减8dB → 001000
            8'd17:  gain_data <= 8'h09; // 17dB → 衰减9dB → 001001
            8'd16:  gain_data <= 8'h0A; // 16dB → 衰减10dB → 001010
            8'd15:  gain_data <= 8'h0B; // 15dB → 衰减11dB → 001011
            8'd14:  gain_data <= 8'h0C; // 14dB → 衰减12dB → 001100
            8'd13:  gain_data <= 8'h0D; // 13dB → 衰减13dB → 001101
            8'd12:  gain_data <= 8'h0E; // 12dB → 衰减14dB → 001110
            8'd11:  gain_data <= 8'h0F; // 11dB → 衰减15dB → 001111
            8'd10:  gain_data <= 8'h10; // 10dB → 衰减16dB → 010000
            8'd9:   gain_data <= 8'h11; // 9dB → 衰减17dB → 010001
            8'd8:   gain_data <= 8'h12; // 8dB → 衰减18dB → 010010
            8'd7:   gain_data <= 8'h13; // 7dB → 衰减19dB → 010011
            8'd6:   gain_data <= 8'h14; // 6dB → 衰减20dB → 010100
            8'd5:   gain_data <= 8'h15; // 5dB → 衰减21dB → 010101
            8'd4:   gain_data <= 8'h16; // 4dB → 衰减22dB → 010110
            8'd3:   gain_data <= 8'h17; // 3dB → 衰减23dB → 010111
            8'd2:   gain_data <= 8'h18; // 2dB → 衰减24dB → 011000
            8'd1:   gain_data <= 8'h19; // 1dB → 衰减25dB → 011001
            8'd0:   gain_data <= 8'h1A; // 0dB → 衰减26dB → 011010
            8'd250: gain_data <= 8'h1B; // -1dB → 衰减27dB → 011011（用8位补码表示-1=255，此处简化为250，可根据FPGA位宽调整）
            8'd249: gain_data <= 8'h1C; // -2dB → 衰减28dB → 011100
            8'd248: gain_data <= 8'h1D; // -3dB → 衰减29dB → 011101
            8'd247: gain_data <= 8'h1E; // -4dB → 衰减30dB → 011110
            8'd246: gain_data <= 8'h1F; // -5dB → 衰减31dB → 011111
            8'd245: gain_data <= 8'h20; // -6dB → 衰减32dB → 100000
            default: gain_data <= 8'h20; // 默认-6dB
        endcase
    end
end

// -------------------------- 第三步：16位传输数据拼接（8位地址+8位数据）--------------------------
localparam REG_GAIN_ADDR = 8'h02; // 增益控制寄存器地址（手册9.6节，A[6:0]=0000010）

// -------------------------- 第四步：SPI状态机（控制传输流程）--------------------------
localparam IDLE        = 3'd0;  // 空闲状态
localparam CS_LOW      = 3'd1;  // 拉低CS（满足setup时间）
localparam SEND_ADDR   = 3'd2;  // 发送8位寄存器地址（读写共用）
localparam WRITE_DATA  = 3'd3;  // 发送8位写数据（写操作）
localparam READ_DATA   = 3'd4;  // 读取8位数据（读操作）
localparam CS_HIGH     = 3'd5;  // 拉高CS（满足hold时间）
localparam DONE        = 3'd6;  // 操作完成

reg [2:0] current_state;
reg [2:0] next_state;
reg [4:0] bit_cnt; // 16位数据计数（0~15）
reg [2:0] cs_delay_cnt; // CS延迟计数器（满足setup/hold≥3ns）

// 状态寄存器
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        current_state <= IDLE;
    end else begin
        current_state <= next_state;
    end
end

// 下一状态逻辑
always @(*) begin
    next_state = current_state;
    case(current_state)
        IDLE: begin
            if(config_en == 1'b0) begin
                next_state = CS_LOW; // 触发配置，进入拉低CS状态
            end
        end
        CS_LOW: begin
            if(sclk_negedge) begin // 延迟3个系统时钟（50MHz时钟周期20ns，≥3ns）
                next_state = SEND_ADDR;
            end
        end
        SEND_ADDR: begin
            if(bit_cnt == 5'd7 && sclk_posedge) begin // 16位数据发送完成
                next_state = read_en ? WRITE_DATA : READ_DATA;// 读→读数据，写→写数据
            end
        end
        WRITE_DATA: begin
            // 8位数据发送完成（bit_cnt从8→15，共16个SCLK）
            if(bit_cnt == 5'd15 && sclk_posedge) begin
                next_state = CS_HIGH;
            end
        end
        READ_DATA: begin
            // 8位数据读取完成（bit_cnt从8→15，共16个SCLK）
            if(bit_cnt == 5'd15 && sclk_posedge) begin
                next_state = CS_HIGH;
            end
        end
        CS_HIGH: begin
            if(cs_delay_cnt == 3'd5) begin // 延迟5个系统时钟，满足hold时间
                next_state = DONE;
            end
        end
        DONE: begin
            if(config_en == 1'b1) begin // 配置使能拉低，回到空闲
                next_state = IDLE;
            end
        end
    endcase
end

// 输出控制逻辑
always @(posedge clk_50MHz or negedge rst_n) begin
    if(!rst_n) begin
        spi_cs_n <= 1'b1; // 空闲时CS拉高
        spi_cs_n_r <= 1'b1;
        spi_sdi <= 1'b0;
        spi_rx_data <= 8'd0;
        bit_cnt <= 5'd0;
        cs_delay_cnt <= 3'd0;
    end else begin
        case(current_state)
            IDLE: begin
                spi_cs_n <= 1'b1;
                spi_cs_n_r <= 1'b1;
                spi_sdi <= 1'b0;
                spi_rx_data <= 8'd0;
                bit_cnt <= 5'd0;
                cs_delay_cnt <= 3'd0;
            end
            CS_LOW: begin
                spi_cs_n <= 1'b1;
                spi_cs_n_r <= 1'b0; // 拉低CS寄存器
                cs_delay_cnt <= cs_delay_cnt + 3'd1;
            end
            SEND_ADDR: begin
                if(spi_cs_n_r == 1'b0)begin
                	spi_cs_n <= 1'b0;
                end
                cs_delay_cnt <= 3'd0;
                if(sclk_posedge) begin // SCLK上升沿，发送1位数据（从最高位开始）
                    spi_sdi <= REG_GAIN_ADDR[7 - bit_cnt]; // 地址从bit7→bit0
                    bit_cnt <= bit_cnt + 5'd1;
                end
            end
            WRITE_DATA: begin
                spi_cs_n <= 1'b0;
                if(sclk_posedge) begin // SCLK上升沿发送写数据（高位先发）
                    spi_sdi <= gain_data[7 - (bit_cnt - 5'd8)]; // bit_cnt从8→15
                    bit_cnt <= bit_cnt + 5'd1;
                end
            end
            READ_DATA: begin
                spi_cs_n <= 1'b0;
                spi_sdi <= 1'b0; // 读操作时SDI无效，拉低
                if(sclk_negedge) begin // SCLK下降沿采样SDO（数据稳定）
                    spi_rx_data[7 - (bit_cnt - 5'd8)] <= spi_sdo; // 数据从bit7→bit0
                    bit_cnt <= bit_cnt + 5'd1;
                end
            end
            CS_HIGH: begin
                spi_cs_n <= 1'b0;
                cs_delay_cnt <= cs_delay_cnt + 3'd1;
            end
            DONE: begin
            	spi_cs_n <= 1'b1; // 拉高CS
                spi_sdi <= 1'b0;
                bit_cnt <= 5'd0;
                cs_delay_cnt <= 3'd0;
            end
        endcase
    end
end

endmodule
