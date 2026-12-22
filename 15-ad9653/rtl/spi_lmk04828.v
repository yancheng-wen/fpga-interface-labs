`timescale 1ns / 1ns
module spi_lmk04828 (
    input  wire sys_clk,
    input  wire sys_rst,
    output reg  lmk_sclk,
    output reg  lmk_csn,
    inout  wire lmk_sdio,
    output reg  wr_over
);
    parameter FSM_IDLE  = 4'b0001;
    parameter FSM_LOAD  = 4'b0010;
    parameter FSM_SHIFT = 4'b0100;
    parameter FSM_WAIT  = 4'b1000;
    parameter CLK_CNT   = 6'd47;
    parameter REG_CNT   = 8'd135;
    reg  [23:0] r_tx_bit;
    wire        en_flag;
    reg  [15:0] en_flag_cnt;
    reg  [ 3:0] fsm_curr;
    reg  [ 3:0] fsm_next;
    reg  [ 7:0] r_reg_cnt;
    reg  [ 5:0] r_tx_cnt;
    reg         sdo_out_val;
    reg         sdio_oe;
    assign lmk_sdio = (sdio_oe) ? sdo_out_val : 1'bz;
    always @(posedge sys_clk) begin
        if (sys_rst) en_flag_cnt <= 'd0;
        else if (en_flag_cnt <= 16'd29_999) en_flag_cnt <= en_flag_cnt + 1'b1;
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
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            r_tx_bit <= 23'd0;
        end else if (fsm_curr == FSM_LOAD) begin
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
                8'd9: r_tx_bit <= 24'h010014;
                8'd10: r_tx_bit <= 24'h0101AA;
                8'd11: r_tx_bit <= 24'h0102AA;
                8'd12: r_tx_bit <= 24'h0103A0;
                8'd13: r_tx_bit <= 24'h010442;
                8'd14: r_tx_bit <= 24'h010500;
                8'd15: r_tx_bit <= 24'h0106B0;
                8'd16: r_tx_bit <= 24'h010711;
                8'd17: r_tx_bit <= 24'h010818;
                8'd18: r_tx_bit <= 24'h0109AA;
                8'd19: r_tx_bit <= 24'h010AAA;
                8'd20: r_tx_bit <= 24'h010B00;
                8'd21: r_tx_bit <= 24'h010C02;
                8'd22: r_tx_bit <= 24'h010D00;
                8'd23: r_tx_bit <= 24'h010EF0;
                8'd24: r_tx_bit <= 24'h010F00;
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
                8'd36: r_tx_bit <= 24'h011B01;
                8'd37: r_tx_bit <= 24'h011C22;
                8'd38: r_tx_bit <= 24'h011D00;
                8'd39: r_tx_bit <= 24'h011E71;
                8'd40: r_tx_bit <= 24'h011F01;
                8'd41: r_tx_bit <= 24'h012018;
                8'd42: r_tx_bit <= 24'h0121AA;
                8'd43: r_tx_bit <= 24'h0122AA;
                8'd44: r_tx_bit <= 24'h012301;
                8'd45: r_tx_bit <= 24'h012422;
                8'd46: r_tx_bit <= 24'h012500;
                8'd47: r_tx_bit <= 24'h012679;
                8'd48: r_tx_bit <= 24'h012700;
                8'd49: r_tx_bit <= 24'h012818;
                8'd50: r_tx_bit <= 24'h0129AA;
                8'd51: r_tx_bit <= 24'h012AAA;
                8'd52: r_tx_bit <= 24'h012B01;
                8'd53: r_tx_bit <= 24'h012C22;
                8'd54: r_tx_bit <= 24'h012D00;
                8'd55: r_tx_bit <= 24'h012E79;
                8'd56: r_tx_bit <= 24'h012F00;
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
                8'd74: r_tx_bit <= 24'h014101;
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
                8'd107: r_tx_bit <= 24'h0162A5;
                8'd108: r_tx_bit <= 24'h016300;
                8'd109: r_tx_bit <= 24'h016400;
                8'd110: r_tx_bit <= 24'h016501;
                8'd111: r_tx_bit <= 24'h0171AA;
                8'd112: r_tx_bit <= 24'h017202;
                8'd113: r_tx_bit <= 24'h017C15;
                8'd114: r_tx_bit <= 24'h017D33;
                8'd115: r_tx_bit <= 24'h016600;
                8'd116: r_tx_bit <= 24'h016700;
                8'd117: r_tx_bit <= 24'h016819;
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
                8'd133: r_tx_bit <= 24'h1FFD00;
                8'd134: r_tx_bit <= 24'h1FFE00;
                8'd135: r_tx_bit <= 24'h1FFF53;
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
            lmk_sclk    <= 1'b0;
            lmk_csn     <= 1'b1;
            sdo_out_val <= 1'b0;
            sdio_oe     <= 1'b0;
        end else begin
            if (fsm_curr == FSM_SHIFT) lmk_csn <= 1'b0;
            else lmk_csn <= 1'b1;
            if (fsm_curr == FSM_SHIFT) sdio_oe <= 1'b1;
            else sdio_oe <= 1'b0;
            if (fsm_curr == FSM_SHIFT) begin
                case (r_tx_cnt[0])
                    1'b0: begin
                        lmk_sclk    <= 1'b0;
                        sdo_out_val <= r_tx_bit[23-r_tx_cnt[5:1]];
                    end
                    1'b1: begin
                        lmk_sclk <= 1'b1;
                    end
                endcase
            end else begin
                lmk_sclk    <= 1'b0;
                sdo_out_val <= 1'b0;
            end
        end
    end
    always @(posedge sys_clk) begin
        if (sys_rst) wr_over <= 1'b0;
        else if ((fsm_curr == FSM_WAIT) && (r_reg_cnt == REG_CNT)) wr_over <= 1'b1;
    end
endmodule
