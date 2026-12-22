`timescale 1ns / 1ps
module spi_lmk04828 (
    input  wire         sys_clk,
    input  wire         sys_rst,
    output wire         cmd_ready,
    input  wire         cmd_en,
    input  wire [01:00] cmd_data,
    input  wire [12:00] rd_addr,
    input  wire [07:00] wr_data,
    output reg          wr_over,
    output reg          status_en,
    output reg  [07:00] status_reg,
    input  wire         lmk_status_ld,
    output wire [01:00] lmk_clkin_sel,
    output wire         lmk_reset,
    output wire         lmk_sync,
    output reg          lmk_sclk,
    output reg          lmk_csn,
    output reg          lmk_sdo,
    output wire         lmk_sdo_en,
    input  wire         lmk_sdi,
    input  wire         pxi_fpga_start
);
    parameter  CLK_CNT = 6'd47;
    parameter  REG_CNT = 8'd150;
    parameter  FSM_IDLE    = 3'h0;
    parameter  FSM_DATA    = 3'h1;
    parameter  FSM_WR_DATA = 3'h2;
    parameter  FSM_WAIT    = 3'h3;
    parameter  FSM_RD_DATA = 3'h4;
    parameter  FSM_WRITE_SINGLE = 3'h5;
    reg          r_cmd_en;
    reg  [01:00] r_cmd_data;
    reg  [12:00] r_rd_addr;
    reg  [05:00] r_tx_cnt;
    reg  [07:00] r_reg_cnt;
    reg  [23:00] r_tx_bit;
    reg  [02:00] fsm_curr;
    reg  [02:00] fsm_next;
    reg  [31:00] sync_cnt;
    wire         stop_flag;
    wire         stop_flag_2;
    reg  [ 31:0] stop_cnt;
    reg  [ 31:0] stop_cnt_2;
    reg          r_lmk_sync;
    reg          delay_flag = 1'b0;
    assign cmd_ready  = (cmd_en || r_cmd_en) ? 1'b0 : ((fsm_curr == FSM_IDLE) ? 1'b1 : 1'b0);
    assign lmk_sdo_en = (fsm_curr == FSM_RD_DATA && r_tx_cnt >= 6'd33) ? 1'b0 : 1'b1;
    assign lmk_sync   = (stop_flag_2 || delay_flag) ? 1'bz : 1'b1;
    always @(posedge sys_clk) begin
        if (sys_rst) stop_cnt <= 1'b0;
        else if ((r_reg_cnt == 'd132) && (fsm_curr == FSM_WAIT)) stop_cnt <= 1'b1;
        else if (stop_cnt >= 1 && (stop_cnt <= 'd50)) stop_cnt <= stop_cnt + 1'b1;
        else stop_cnt <= stop_cnt;
    end
    assign stop_flag = ((stop_cnt >= 1) & (stop_cnt <= 'd50)) ? 1 : 0;
    always @(posedge sys_clk) begin
        if (sys_rst) stop_cnt_2 <= 1'b0;
        else if ((r_reg_cnt == 'd135) && (fsm_curr == FSM_WAIT)) stop_cnt_2 <= 1'b1;
        else if (stop_cnt_2 >= 1 & (stop_cnt_2 <= 'd50_000_000)) stop_cnt_2 <= stop_cnt_2 + 1'b1;
        else stop_cnt_2 <= stop_cnt_2;
    end
    assign stop_flag_2 = ((stop_cnt_2 >= 1) & (stop_cnt_2 <= 'd50_000_000)) ? 1 : 0;
    always @(posedge sys_clk or posedge sys_rst) begin
        if (sys_rst) delay_flag <= 1'b0;
        else if (fsm_curr > 0) begin
            if (stop_flag_2) delay_flag <= 1'b1;
            else delay_flag <= delay_flag;
        end else delay_flag <= 1'b0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            r_cmd_en   <= 1'b0;
            r_cmd_data <= 2'd0;
        end else begin
            r_cmd_en <= cmd_en;
            if (cmd_en == 1'b1) r_cmd_data <= cmd_data;
            else r_cmd_data <= r_cmd_data;
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_rd_addr <= 'd0;
        else r_rd_addr <= rd_addr;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_tx_cnt <= 'd0;
        else
    if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) || (fsm_curr == FSM_WRITE_SINGLE))
            r_tx_cnt <= r_tx_cnt + 1'b1;
        else r_tx_cnt <= 'd0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_reg_cnt <= 'd0;
        else if (fsm_curr == FSM_IDLE) r_reg_cnt <= 'd0;
        else if ((fsm_curr == FSM_WAIT) && (~stop_flag_2) && (~stop_flag))
            r_reg_cnt <= r_reg_cnt + 1'b1;
        else r_reg_cnt <= r_reg_cnt;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            r_tx_bit <= 23'd0;
        end else begin
            if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd0)) begin
                r_tx_bit <= {1'b1, 2'b00, r_rd_addr, 8'd0};
            end else if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd2))
                r_tx_bit <= {1'b0, 2'b00, r_rd_addr, wr_data};
            else if (fsm_curr == FSM_DATA) begin
                case (r_reg_cnt)
                    8'd0: r_tx_bit <= 24'h000090;
                    8'd1: r_tx_bit <= 24'h000010;
                    8'd2: r_tx_bit <= 24'h000200;
                    8'd3: r_tx_bit <= 24'h000306;
                    8'd4: r_tx_bit <= 24'h0004D0;
                    8'd5: r_tx_bit <= 24'h00055B;
                    8'd6: r_tx_bit <= 24'h000600;
                    8'd7: r_tx_bit <= 24'h000C51;
                    8'd8: r_tx_bit <= 24'h000D04;
                    8'd9: r_tx_bit <= 24'h01001E;
                    8'd10: r_tx_bit <= 24'h0101AA;
                    8'd11: r_tx_bit <= 24'h0102AA;
                    8'd12: r_tx_bit <= 24'h0103A0;
                    8'd13: r_tx_bit <= 24'h010442;
                    8'd14: r_tx_bit <= 24'h010500;
                    8'd15: r_tx_bit <= 24'h010600;
                    8'd16: r_tx_bit <= 24'h010711;
                    8'd17: r_tx_bit <= 24'h01081E;
                    8'd18: r_tx_bit <= 24'h0109AA;
                    8'd19: r_tx_bit <= 24'h010AAA;
                    8'd20: r_tx_bit <= 24'h010B00;
                    8'd21: r_tx_bit <= 24'h010C42;
                    8'd22: r_tx_bit <= 24'h010D00;
                    8'd23: r_tx_bit <= 24'h010E30;
                    8'd24: r_tx_bit <= 24'h010F11;
                    8'd25: r_tx_bit <= 24'h011018;
                    8'd26: r_tx_bit <= 24'h0111AA;
                    8'd27: r_tx_bit <= 24'h0112AA;
                    8'd28: r_tx_bit <= 24'h011301;
                    8'd29: r_tx_bit <= 24'h011422;
                    8'd30: r_tx_bit <= 24'h011500;
                    8'd31: r_tx_bit <= 24'h011679;
                    8'd32: r_tx_bit <= 24'h011700;
                    8'd33: r_tx_bit <= 24'h011818;
                    8'd34: r_tx_bit <= 24'h0119AA;
                    8'd35: r_tx_bit <= 24'h011AAA;
                    8'd36: r_tx_bit <= 24'h011B00;
                    8'd37: r_tx_bit <= 24'h011C22;
                    8'd38: r_tx_bit <= 24'h011D00;
                    8'd39: r_tx_bit <= 24'h011E71;
                    8'd40: r_tx_bit <= 24'h011F01;
                    8'd41: r_tx_bit <= 24'h012018;
                    8'd42: r_tx_bit <= 24'h0121AA;
                    8'd43: r_tx_bit <= 24'h0122AA;
                    8'd44: r_tx_bit <= 24'h012300;
                    8'd45: r_tx_bit <= 24'h012402;
                    8'd46: r_tx_bit <= 24'h012500;
                    8'd47: r_tx_bit <= 24'h012671;
                    8'd48: r_tx_bit <= 24'h012711;
                    8'd49: r_tx_bit <= 24'h012818;
                    8'd50: r_tx_bit <= 24'h0129AA;
                    8'd51: r_tx_bit <= 24'h012AAA;
                    8'd52: r_tx_bit <= 24'h012B00;
                    8'd53: r_tx_bit <= 24'h012C22;
                    8'd54: r_tx_bit <= 24'h012D00;
                    8'd55: r_tx_bit <= 24'h012E71;
                    8'd56: r_tx_bit <= 24'h012F01;
                    8'd57: r_tx_bit <= 24'h013018;
                    8'd58: r_tx_bit <= 24'h0131AA;
                    8'd59: r_tx_bit <= 24'h0132AA;
                    8'd60: r_tx_bit <= 24'h013301;
                    8'd61: r_tx_bit <= 24'h013422;
                    8'd62: r_tx_bit <= 24'h013500;
                    8'd63: r_tx_bit <= 24'h013679;
                    8'd64: r_tx_bit <= 24'h013733;
                    8'd65: r_tx_bit <= 24'h013804;
                    8'd66: r_tx_bit <= 24'h013902;
                    8'd67: r_tx_bit <= 24'h013A00;
                    8'd68: r_tx_bit <= 24'h013BF0;
                    8'd69: r_tx_bit <= 24'h013C00;
                    8'd70: r_tx_bit <= 24'h013D08;
                    8'd71: r_tx_bit <= 24'h013E03;
                    8'd72: r_tx_bit <= 24'h013F00;
                    8'd73: r_tx_bit <= 24'h014080;
                    8'd74: r_tx_bit <= 24'h014103;
                    8'd75: r_tx_bit <= 24'h014200;
                    8'd76: r_tx_bit <= 24'h014310;
                    8'd77: r_tx_bit <= 24'h014400;
                    8'd78: r_tx_bit <= 24'h01457F;
                    8'd79: r_tx_bit <= 24'h014600;
                    8'd80: r_tx_bit <= 24'h01472F;
                    8'd81: r_tx_bit <= 24'h014833;
                    8'd82: r_tx_bit <= 24'h014973;
                    8'd83: r_tx_bit <= 24'h014A02;
                    8'd84: r_tx_bit <= 24'h014B0E;
                    8'd85: r_tx_bit <= 24'h014C00;
                    8'd86: r_tx_bit <= 24'h014D00;
                    8'd87: r_tx_bit <= 24'h014EC0;
                    8'd88: r_tx_bit <= 24'h014F7F;
                    8'd89: r_tx_bit <= 24'h015001;
                    8'd90: r_tx_bit <= 24'h015102;
                    8'd91: r_tx_bit <= 24'h015200;
                    8'd92: r_tx_bit <= 24'h015300;
                    8'd93: r_tx_bit <= 24'h01547B;
                    8'd94: r_tx_bit <= 24'h015500;
                    8'd95: r_tx_bit <= 24'h015678;
                    8'd96: r_tx_bit <= 24'h015700;
                    8'd97: r_tx_bit <= 24'h015896;
                    8'd98: r_tx_bit <= 24'h015900;
                    8'd99: r_tx_bit <= 24'h015A96;
                    8'd100: r_tx_bit <= 24'h015BD6;
                    8'd101: r_tx_bit <= 24'h015C20;
                    8'd102: r_tx_bit <= 24'h015D00;
                    8'd103: r_tx_bit <= 24'h015E00;
                    8'd104: r_tx_bit <= 24'h015F03;
                    8'd105: r_tx_bit <= 24'h016000;
                    8'd106: r_tx_bit <= 24'h016101;
                    8'd107: r_tx_bit <= 24'h0162C5;
                    8'd108: r_tx_bit <= 24'h016300;
                    8'd109: r_tx_bit <= 24'h016400;
                    8'd110: r_tx_bit <= 24'h01650C;
                    8'd111: r_tx_bit <= 24'h0171AA;
                    8'd112: r_tx_bit <= 24'h017202;
                    8'd113: r_tx_bit <= 24'h017C15;
                    8'd114: r_tx_bit <= 24'h017D33;
                    8'd115: r_tx_bit <= 24'h016600;
                    8'd116: r_tx_bit <= 24'h016700;
                    8'd117: r_tx_bit <= 24'h016805;
                    8'd118: r_tx_bit <= 24'h016959;
                    8'd119: r_tx_bit <= 24'h016A20;
                    8'd120: r_tx_bit <= 24'h016B00;
                    8'd121: r_tx_bit <= 24'h016C00;
                    8'd122: r_tx_bit <= 24'h016D00;
                    8'd123: r_tx_bit <= 24'h016E13;
                    8'd124: r_tx_bit <= 24'h017300;
                    8'd125: r_tx_bit <= 24'h018200;
                    8'd126: r_tx_bit <= 24'h018300;
                    8'd127: r_tx_bit <= 24'h018400;
                    8'd128: r_tx_bit <= 24'h018500;
                    8'd129: r_tx_bit <= 24'h018800;
                    8'd130: r_tx_bit <= 24'h018900;
                    8'd131: r_tx_bit <= 24'h018A00;
                    8'd132: r_tx_bit <= 24'h018B00;
                    8'd133: r_tx_bit <= 24'h013900;
                    8'd134: r_tx_bit <= 24'h014400;
                    8'd135: r_tx_bit <= 24'h014311;
                    8'd136: r_tx_bit <= 24'h0144FF;
                    8'd137: r_tx_bit <= 24'h014301;
                    8'd138: r_tx_bit <= 24'h013903;
                    8'd139: r_tx_bit <= 24'h1FFD00;
                    8'd140: r_tx_bit <= 24'h1FFE00;
                    8'd141: r_tx_bit <= 24'h1FFF53;
                    default: r_tx_bit <= r_tx_bit;
                endcase
            end else begin
                r_tx_bit <= r_tx_bit;
            end
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) fsm_curr <= FSM_IDLE;
        else fsm_curr <= fsm_next;
    end
    always @(*) begin
        case (fsm_curr)
            FSM_IDLE: begin
                if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd0)) fsm_next = FSM_RD_DATA;
                else if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd1)) fsm_next = FSM_DATA;
                else if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd2)) fsm_next = FSM_WRITE_SINGLE;
                else fsm_next = FSM_IDLE;
            end
            FSM_DATA: begin
                if ((stop_flag) || (stop_flag_2)) fsm_next = FSM_DATA;
                else fsm_next = FSM_WR_DATA;
            end
            FSM_WR_DATA: begin
                if (r_tx_cnt == CLK_CNT) fsm_next = FSM_WAIT;
                else fsm_next = FSM_WR_DATA;
            end
            FSM_WAIT: begin
                if (r_reg_cnt == REG_CNT) fsm_next = FSM_IDLE;
                else fsm_next = FSM_DATA;
            end
            FSM_RD_DATA: begin
                if (r_tx_cnt == CLK_CNT + 1) fsm_next = FSM_IDLE;
                else fsm_next = FSM_RD_DATA;
            end
            FSM_WRITE_SINGLE: begin
                if (r_tx_cnt == CLK_CNT) fsm_next = FSM_WAIT;
                else fsm_next = FSM_WR_DATA;
            end
            default: fsm_next = FSM_IDLE;
        endcase
    end
    always @(posedge sys_clk) begin
        if (sys_rst) wr_over <= 1'b0;
        else if ((fsm_curr == FSM_WAIT) && (r_reg_cnt == REG_CNT)) wr_over <= 1'b1;
        else wr_over <= wr_over;
    end
    assign lmk_clkin_sel = 2'b00;
    assign lmk_reset     = sys_rst;
    always @(posedge sys_clk) begin
        if (sys_rst) sync_cnt <= 12'd0;
        else if (sync_cnt == 32'd100_000_000) sync_cnt <= sync_cnt;
        else sync_cnt <= sync_cnt + 1'b1;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_lmk_sync <= 1'b0;
        else if (sync_cnt == 32'd100_000_000) r_lmk_sync <= 1'b1;
        else r_lmk_sync <= r_lmk_sync;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            lmk_sclk <= 1'b0;
            lmk_csn  <= 1'b1;
            lmk_sdo  <= 1'b1;
        end else begin
            if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) || (fsm_curr == FSM_WRITE_SINGLE))
        begin
                if (lmk_csn == 1'b0) lmk_sclk <= ~lmk_sclk;
                else lmk_sclk <= 1'b0;
                lmk_csn <= 1'b0;
            end else begin
                lmk_sclk <= 1'b0;
                lmk_csn  <= 1'b1;
            end
            if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) || (fsm_curr == FSM_WRITE_SINGLE))
        begin
                case (r_tx_cnt)
                    6'd0: lmk_sdo <= r_tx_bit[23];
                    6'd2: lmk_sdo <= r_tx_bit[22];
                    6'd4: lmk_sdo <= r_tx_bit[21];
                    6'd6: lmk_sdo <= r_tx_bit[20];
                    6'd8: lmk_sdo <= r_tx_bit[19];
                    6'd10: lmk_sdo <= r_tx_bit[18];
                    6'd12: lmk_sdo <= r_tx_bit[17];
                    6'd14: lmk_sdo <= r_tx_bit[16];
                    6'd16: lmk_sdo <= r_tx_bit[15];
                    6'd18: lmk_sdo <= r_tx_bit[14];
                    6'd20: lmk_sdo <= r_tx_bit[13];
                    6'd22: lmk_sdo <= r_tx_bit[12];
                    6'd24: lmk_sdo <= r_tx_bit[11];
                    6'd26: lmk_sdo <= r_tx_bit[10];
                    6'd28: lmk_sdo <= r_tx_bit[9];
                    6'd30: lmk_sdo <= r_tx_bit[8];
                    6'd32: lmk_sdo <= r_tx_bit[7];
                    6'd34: lmk_sdo <= r_tx_bit[6];
                    6'd36: lmk_sdo <= r_tx_bit[5];
                    6'd38: lmk_sdo <= r_tx_bit[4];
                    6'd40: lmk_sdo <= r_tx_bit[3];
                    6'd42: lmk_sdo <= r_tx_bit[2];
                    6'd44: lmk_sdo <= r_tx_bit[1];
                    6'd46: lmk_sdo <= r_tx_bit[0];
                    default: lmk_sdo <= lmk_sdo;
                endcase
            end else begin
                lmk_sdo <= 1'b1;
            end
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            status_en  <= 1'b0;
            status_reg <= 8'd0;
        end else begin
            if (fsm_curr == FSM_RD_DATA) begin
                case (r_tx_cnt)
                    6'd33:   status_reg <= {lmk_sdi, status_reg[6:0]};
                    6'd35:   status_reg <= {status_reg[7], lmk_sdi, status_reg[5:0]};
                    6'd37:   status_reg <= {status_reg[7:6], lmk_sdi, status_reg[4:0]};
                    6'd39:   status_reg <= {status_reg[7:5], lmk_sdi, status_reg[3:0]};
                    6'd41:   status_reg <= {status_reg[7:4], lmk_sdi, status_reg[2:0]};
                    6'd43:   status_reg <= {status_reg[7:3], lmk_sdi, status_reg[1:0]};
                    6'd45:   status_reg <= {status_reg[7:2], lmk_sdi, status_reg[0]};
                    6'd47:   status_reg <= {status_reg[7:1], lmk_sdi};
                    default: status_reg <= status_reg;
                endcase
                if (r_tx_cnt == 6'd47) status_en <= 1'b1;
                else status_en <= 1'b0;
            end else begin
                status_reg <= status_reg;
                status_en  <= 'b0;
            end
        end
    end
endmodule
