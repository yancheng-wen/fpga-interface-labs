`timescale 1ns / 1ps
module spi_ad9653 (
    input  wire sys_clk,
    input  wire sys_rst,
    input  wire cmd_en,
    output reg  ad_sclk,
    output reg  ad_csn,
    inout  wire ad_sdio,
    output reg  wr_over
);
    parameter FSM_IDLE  = 4'b0001;
    parameter FSM_LOAD  = 4'b0010;
    parameter FSM_SHIFT = 4'b0100;
    parameter FSM_WAIT  = 4'b1000;
    parameter CLK_CNT   = 6'd47;
    parameter REG_CNT   = 8'd20;
    reg  [23:0] r_tx_bit;
    wire        en_flag;
    reg  [15:0] en_flag_cnt;
    reg  [ 3:0] fsm_curr;
    reg  [ 3:0] fsm_next;
    reg  [ 7:0] r_reg_cnt;
    reg  [ 5:0] r_tx_cnt;
    reg         sdo_out_val;
    reg         sdio_oe;
    assign ad_sdio = (sdio_oe) ? sdo_out_val : 1'bz;
    always @(posedge sys_clk) begin
        if (sys_rst) en_flag_cnt <= 'd0;
        else if ((en_flag_cnt <= 16'd29_999) && (cmd_en)) en_flag_cnt <= en_flag_cnt + 1'b1;
    end
    assign en_flag = (en_flag_cnt == 16'd29_998);
    always @(posedge sys_clk) begin
        if (sys_rst) fsm_curr <= FSM_IDLE;
        else fsm_curr <= fsm_next;
    end
    always @(*) begin
        case (fsm_curr)
            FSM_IDLE:  fsm_next = (en_flag) ? FSM_LOAD : FSM_IDLE;
            FSM_LOAD:  fsm_next = FSM_SHIFT;
            FSM_SHIFT: fsm_next = (r_tx_cnt == CLK_CNT) ? FSM_WAIT : FSM_SHIFT;
            FSM_WAIT:  fsm_next = (r_reg_cnt == REG_CNT) ? FSM_IDLE : FSM_LOAD;
            default:   fsm_next = FSM_IDLE;
        endcase
    end
    wire probe_in0;
    wire [23:0] probe_out0_test_mode;

    always @(posedge sys_clk) begin
        if (sys_rst) begin
            r_tx_bit <= 23'd0;
        end else if (fsm_curr == FSM_LOAD) begin
            case (r_reg_cnt)
                8'd0: r_tx_bit <= 24'h00003c;
                8'd1: r_tx_bit <= 24'h000099;
                8'd2: r_tx_bit <= 24'h000d00;
                8'd7: r_tx_bit <= 24'h001501;
                8'd8: r_tx_bit <= 24'h010006;
                8'd9: r_tx_bit <= 24'h000900;
                8'd10: r_tx_bit <= 24'h00040f;
                8'd15: r_tx_bit <= 24'h00FF01;
                default: r_tx_bit <= 24'h000000;
            endcase
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_reg_cnt <= 'd0;
        else if (fsm_curr == FSM_IDLE) r_reg_cnt <= 'd0;
        else if (fsm_curr == FSM_WAIT) r_reg_cnt <= r_reg_cnt + 1'b1;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_tx_cnt <= 'd0;
        else if (fsm_curr == FSM_SHIFT) r_tx_cnt <= r_tx_cnt + 1'b1;
        else r_tx_cnt <= 'd0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            ad_sclk     <= 1'b0;
            ad_csn      <= 1'b1;
            sdo_out_val <= 1'b0;
            sdio_oe     <= 1'b0;
        end else begin
            if (fsm_curr == FSM_SHIFT) ad_csn <= 1'b0;
            else ad_csn <= 1'b1;
            if (fsm_curr == FSM_SHIFT) sdio_oe <= 1'b1;
            else sdio_oe <= 1'b0;
            if (fsm_curr == FSM_SHIFT) begin
                case (r_tx_cnt[0])
                    1'b0: begin
                        ad_sclk     <= 1'b0;
                        sdo_out_val <= r_tx_bit[23-r_tx_cnt[5:1]];
                    end
                    1'b1: begin
                        ad_sclk <= 1'b1;
                    end
                endcase
            end else begin
                ad_sclk     <= 1'b0;
                sdo_out_val <= 1'b0;
            end
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) wr_over <= 1'b0;
        else if ((fsm_curr == FSM_WAIT) && (r_reg_cnt == REG_CNT)) wr_over <= 1'b1;
    end
endmodule
