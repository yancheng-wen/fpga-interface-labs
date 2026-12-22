`timescale 1ns / 1ps
module control_ad9680 (
    input  wire         sys_clk,
    input  wire         sys_rst,
    input  wire         adc_config_en,
    input  wire         rx_sync,
    input  wire         rx_sync_2,
    input  wire         cmd_ready,
    output reg          cmd_en,
    output reg  [01:00] cmd_data,
    output reg  [14:00] rd_addr,
    input  wire         wr_over,
    input  wire         status_en,
    input  wire [07:00] status_reg,
    output reg          config_over,
    output              sync_lost_rst
);
    parameter FSM_IDLE = 6'b000001;
    parameter FSM_PWDN = 6'b000010;
    parameter FSM_RST = 6'b000100;
    parameter FSM_DELAY = 6'b001000;
    parameter FSM_WIRTE = 6'b010000;
    parameter FSM_WAIT = 6'b100000;
    parameter DELAY_10MS = 17'd10_0000;
    reg  [01:00] r_adc_config_en;
    wire         w_vio_restart;
    wire         w_vio_cmd_en;
    wire [01:00] w_vio_cmd_data;
    wire [14:00] w_vio_rd_addr;
    reg  [16:00] r_delay_cnt;
    reg  [05:00] fsm_curr;
    reg  [05:00] fsm_next;
    reg          rx_sync_d1;
    reg          rx_sync_d2;
    reg          rx_sync_2_d1;
    reg          rx_sync_2_d2;
    reg          sync_lost_restart;
    reg  [ 31:0] sync_lost_cnt;
    reg  [ 27:0] cnt_reset = 1'b0;
    always @(posedge sys_clk) begin
        if (cnt_reset < 'd84_999_999) cnt_reset <= cnt_reset + 1'b1;
        else cnt_reset <= cnt_reset;
    end
    assign sync_lost_rst = ((cnt_reset > 'd79_999_999) & (cnt_reset < 'd84_999_999)) ? 1 : 0;
    always @(posedge sys_clk) begin
        if (sys_rst) r_adc_config_en <= 2'd0;
        else r_adc_config_en <= {r_adc_config_en[0], adc_config_en};
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_delay_cnt <= 17'd0;
        else if ((fsm_curr == FSM_PWDN) || (fsm_curr == FSM_DELAY))
            r_delay_cnt <= r_delay_cnt + 1'b1;
        else r_delay_cnt <= 17'd0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) fsm_curr <= FSM_IDLE;
        else fsm_curr <= fsm_next;
    end
    always @(*) begin
        case (fsm_curr)
            FSM_IDLE: begin
                if (r_adc_config_en == 2'b01) fsm_next = FSM_PWDN;
                else fsm_next = FSM_IDLE;
            end
            FSM_PWDN: begin
                if (r_delay_cnt == DELAY_10MS) fsm_next = FSM_RST;
                else fsm_next = FSM_PWDN;
            end
            FSM_RST: begin
                if (cmd_ready == 1'b1) fsm_next = FSM_DELAY;
                else fsm_next = FSM_RST;
            end
            FSM_DELAY: begin
                if (r_delay_cnt == DELAY_10MS) fsm_next = FSM_WIRTE;
                else fsm_next = FSM_DELAY;
            end
            FSM_WIRTE: begin
                if (cmd_ready == 1'b1) fsm_next = FSM_WAIT;
                else fsm_next = FSM_WIRTE;
            end
            FSM_WAIT: begin
                if (w_vio_restart == 1'b1 | sync_lost_restart == 1'b1) fsm_next = FSM_RST;
                else fsm_next = FSM_WAIT;
            end
            default: fsm_next = FSM_IDLE;
        endcase
    end
    always @(posedge sys_clk) begin
        if (sys_rst) config_over <= 1'b0;
        else if (fsm_curr == FSM_WAIT) config_over <= 1'b1;
        else config_over <= 1'b0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            cmd_en   <= 1'b0;
            cmd_data <= 2'd0;
            rd_addr  <= 15'd0;
        end else begin
            case (fsm_curr)
                FSM_IDLE: begin
                    if ((cmd_ready == 1'b1) && (r_adc_config_en == 2'b01)) begin
                        cmd_en   <= 1'b1;
                        cmd_data <= 2'd2;
                        rd_addr  <= 15'd0;
                    end else begin
                        cmd_en   <= 1'b0;
                        cmd_data <= 2'd0;
                        rd_addr  <= 15'd0;
                    end
                end
                FSM_RST: begin
                    if (cmd_ready == 1'b1) begin
                        cmd_en   <= 1'b1;
                        cmd_data <= 2'd2;
                        rd_addr  <= 15'd0;
                    end else begin
                        cmd_en   <= 1'b0;
                        cmd_data <= 2'd0;
                        rd_addr  <= 15'd0;
                    end
                end
                FSM_WIRTE: begin
                    if (cmd_ready == 1'b1) begin
                        cmd_en   <= 1'b1;
                        cmd_data <= 2'd1;
                        rd_addr  <= 15'd0;
                    end else begin
                        cmd_en   <= 1'b0;
                        cmd_data <= 2'd0;
                        rd_addr  <= 15'd0;
                    end
                end
                default: begin
                    cmd_en   <= w_vio_cmd_en;
                    cmd_data <= w_vio_cmd_data;
                    rd_addr  <= w_vio_rd_addr;
                end
            endcase
        end
    end
    assign w_vio_restart  = 1'b0;
    assign w_vio_cmd_en   = 1'b0;
    assign w_vio_cmd_data = 2'd0;
    assign w_vio_rd_addr  = 15'd0;
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_sync_d1   <= 0;
            rx_sync_d2   <= 0;
            rx_sync_2_d1 <= 0;
            rx_sync_2_d2 <= 0;
        end else begin
            rx_sync_d1   <= rx_sync;
            rx_sync_d2   <= rx_sync_d1;
            rx_sync_2_d1 <= rx_sync_2;
            rx_sync_2_d2 <= rx_sync_2_d1;
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            sync_lost_cnt <= 0;
        end else if (fsm_curr == FSM_WAIT) begin
            if (sync_lost_cnt >= 32'd5_000_000) begin
                sync_lost_cnt <= 32'd5_000_000;
            end else begin
                sync_lost_cnt <= sync_lost_cnt + 1'b1;
            end
        end else begin
            sync_lost_cnt <= 0;
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            sync_lost_restart <= 0;
        end else if (sync_lost_cnt == 32'd5_000_000 & fsm_curr == FSM_WAIT) begin
            if ((~rx_sync) | (~rx_sync_2)) begin
                sync_lost_restart <= 1'b1;
            end else begin
                sync_lost_restart <= 0;
            end
        end else begin
            sync_lost_restart <= 0;
        end
    end
endmodule
