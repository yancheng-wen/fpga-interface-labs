`timescale 1ns / 1ps
module spi_ad9680 (
    input  wire         sys_clk,
    input  wire         sys_rst,
    output wire         cmd_ready,
    input  wire         cmd_en,
    input  wire [01:00] cmd_data,
    input  wire [14:00] rd_addr,
    output reg          wr_over,
    output reg          status_en,
    output reg  [07:00] status_reg,
    output reg          ad9680_pwdn,
    output reg          ad9680_sclk,
    output reg          ad9680_csn,
    inout  tri          ad9680_sdio
);
    `define ADC_TYPE_500M
    parameter  CLK_CNT = 6'd47;
    parameter  REG_CNT = 8'd102;
    parameter  FSM_IDLE    = 3'h0;
    parameter  FSM_DATA    = 3'h1;
    parameter  FSM_WR_DATA = 3'h2;
    parameter  FSM_WAIT    = 3'h3;
    parameter  FSM_RD_DATA = 3'h4;
    parameter  FSM_SFOT_RST= 3'h5;
    reg         r_cmd_en;
    reg [01:00] r_cmd_data;
    reg [14:00] r_rd_addr;
    reg [05:00] r_tx_cnt;
    reg [07:00] r_reg_cnt;
    reg [23:00] r_tx_bit;
    reg [02:00] fsm_curr;
    reg [02:00] fsm_next;
    reg         spi_mosi;
    reg         spi_tir;
    assign cmd_ready = (cmd_en || r_cmd_en) ? 1'b0 : ((fsm_curr == FSM_IDLE) ? 1'b1 : 1'b0);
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
    if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) || (fsm_curr == FSM_SFOT_RST))
            r_tx_cnt <= r_tx_cnt + 1'b1;
        else r_tx_cnt <= 'd0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) r_reg_cnt <= 'd0;
        else if (fsm_curr == FSM_IDLE) r_reg_cnt <= 'd0;
        else if (fsm_curr == FSM_WAIT) r_reg_cnt <= r_reg_cnt + 1'b1;
        else r_reg_cnt <= r_reg_cnt;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            r_tx_bit <= 23'd0;
        end else begin
            if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd0)) begin
                r_tx_bit <= {1'b1, r_rd_addr, 8'd0};
            end else if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd2)) begin
                r_tx_bit <= 24'h000081;
            end else if (fsm_curr == FSM_DATA) begin
                case (r_reg_cnt)
                    8'd0: r_tx_bit <= 24'h000100;
                    8'd1: r_tx_bit <= 24'h000200;
                    8'd2: r_tx_bit <= 24'h000803;
                    8'd3: r_tx_bit <= 24'h000A00;
                    8'd4: r_tx_bit <= 24'h000B01;
                    8'd5: r_tx_bit <= 24'h001500;
                    8'd6: r_tx_bit <= 24'h00166C;
                    8'd7: r_tx_bit <= 24'h001800;
                    8'd8: r_tx_bit <= 24'h002400;
                    8'd9: r_tx_bit <= 24'h00250A;
                    8'd10: r_tx_bit <= 24'h002800;
                    8'd11: r_tx_bit <= 24'h003018;
                    8'd12: r_tx_bit <= 24'h003F00;
                    8'd13: r_tx_bit <= 24'h00403F;
                    8'd14: r_tx_bit <= 24'h010B00;
                    8'd15: r_tx_bit <= 24'h010C00;
                    8'd16: r_tx_bit <= 24'h012002;
                    8'd17: r_tx_bit <= 24'h012100;
                    8'd18: r_tx_bit <= 24'h020000;
                    8'd19: r_tx_bit <= 24'h020100;
                    8'd20: r_tx_bit <= 24'h022800;
                    8'd21: r_tx_bit <= 24'h024500;
                    8'd22: r_tx_bit <= 24'h0247FF;
                    8'd23: r_tx_bit <= 24'h02480F;
                    8'd24: r_tx_bit <= 24'h02491D;
                    8'd25: r_tx_bit <= 24'h024A0A;
                    8'd26: r_tx_bit <= 24'h024B00;
                    8'd27: r_tx_bit <= 24'h024C00;
                    8'd28: r_tx_bit <= 24'h030000;
                    8'd29: r_tx_bit <= 24'h031000;
                    8'd30: r_tx_bit <= 24'h031100;
                    8'd31: r_tx_bit <= 24'h031400;
                    8'd32: r_tx_bit <= 24'h031500;
                    8'd33: r_tx_bit <= 24'h032000;
                    8'd34: r_tx_bit <= 24'h032100;
                    8'd35: r_tx_bit <= 24'h032700;
                    8'd36: r_tx_bit <= 24'h033000;
                    8'd37: r_tx_bit <= 24'h033100;
                    8'd38: r_tx_bit <= 24'h033400;
                    8'd39: r_tx_bit <= 24'h033500;
                    8'd40: r_tx_bit <= 24'h034000;
                    8'd41: r_tx_bit <= 24'h034100;
                    8'd42: r_tx_bit <= 24'h034700;
                    8'd43: r_tx_bit <= 24'h035000;
                    8'd44: r_tx_bit <= 24'h035100;
                    8'd45: r_tx_bit <= 24'h035400;
                    8'd46: r_tx_bit <= 24'h035500;
                    8'd47: r_tx_bit <= 24'h036000;
                    8'd48: r_tx_bit <= 24'h036100;
                    8'd49: r_tx_bit <= 24'h036700;
                    8'd50: r_tx_bit <= 24'h037000;
                    8'd51: r_tx_bit <= 24'h037100;
                    8'd52: r_tx_bit <= 24'h037400;
                    8'd53: r_tx_bit <= 24'h037500;
                    8'd54: r_tx_bit <= 24'h038000;
                    8'd55: r_tx_bit <= 24'h038100;
                    8'd56: r_tx_bit <= 24'h038700;
                    8'd57: r_tx_bit <= 24'h055000;
                    8'd58: r_tx_bit <= 24'h055100;
                    8'd59: r_tx_bit <= 24'h055200;
                    8'd60: r_tx_bit <= 24'h055300;
                    8'd61: r_tx_bit <= 24'h055400;
                    8'd62: r_tx_bit <= 24'h055500;
                    8'd63: r_tx_bit <= 24'h055600;
                    8'd64: r_tx_bit <= 24'h055700;
                    8'd65: r_tx_bit <= 24'h055800;
                    8'd66: r_tx_bit <= 24'h055900;
                    8'd67: r_tx_bit <= 24'h055A00;
                    8'd68: r_tx_bit <= 24'h056101;
                    8'd69: r_tx_bit <= 24'h056200;
                    8'd70: r_tx_bit <= 24'h056300;
                    8'd71: r_tx_bit <= 24'h056400;
                    8'd72: r_tx_bit <= 24'h056E10;
`ifdef ADC_TYPE_500M
                    8'd73: r_tx_bit <= 24'h057088;
`endif
                    8'd74: r_tx_bit <= 24'h057114;
                    8'd75: r_tx_bit <= 24'h057200;
                    8'd76: r_tx_bit <= 24'h057300;
                    8'd77: r_tx_bit <= 24'h057400;
                    8'd78: r_tx_bit <= 24'h057800;
                    8'd79: r_tx_bit <= 24'h058000;
                    8'd80: r_tx_bit <= 24'h058100;
                    8'd81: r_tx_bit <= 24'h058300;
                    8'd82: r_tx_bit <= 24'h058502;
                    8'd83: r_tx_bit <= 24'h058704;
                    8'd84: r_tx_bit <= 24'h058906;
`ifdef ADC_TYPE_500M
                    8'd85: r_tx_bit <= 24'h058B03;
`endif
                    8'd86: r_tx_bit <= 24'h058D1F;
`ifdef ADC_TYPE_500M
                    8'd87: r_tx_bit <= 24'h058E01;
`endif
                    8'd88: r_tx_bit <= 24'h058F0F;
                    8'd89: r_tx_bit <= 24'h05902F;
                    8'd90: r_tx_bit <= 24'h05B0AA;
                    8'd91: r_tx_bit <= 24'h05B200;
                    8'd92: r_tx_bit <= 24'h05B311;
                    8'd93: r_tx_bit <= 24'h05B522;
                    8'd94: r_tx_bit <= 24'h05B633;
                    8'd95: r_tx_bit <= 24'h05BF04;
                    8'd96: r_tx_bit <= 24'h05C100;
                    8'd97: r_tx_bit <= 24'h05C200;
                    8'd98: r_tx_bit <= 24'h05C300;
                    8'd99: r_tx_bit <= 24'h05C400;
                    8'd100: r_tx_bit <= 24'h05C500;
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
                else if ((r_cmd_en == 1'b1) && (r_cmd_data == 2'd2)) fsm_next = FSM_SFOT_RST;
                else fsm_next = FSM_IDLE;
            end
            FSM_DATA: begin
                fsm_next = FSM_WR_DATA;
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
                if (r_tx_cnt == CLK_CNT) fsm_next = FSM_IDLE;
                else fsm_next = FSM_RD_DATA;
            end
            FSM_SFOT_RST: begin
                if (r_tx_cnt == CLK_CNT) fsm_next = FSM_IDLE;
                else fsm_next = FSM_SFOT_RST;
            end
            default: fsm_next = FSM_IDLE;
        endcase
    end
    always @(posedge sys_clk) begin
        if (sys_rst) wr_over <= 1'b0;
        else if ((fsm_curr == FSM_WAIT) && (r_reg_cnt == REG_CNT)) wr_over <= 1'b1;
        else wr_over <= 1'b0;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) spi_tir <= 1'b0;
        else if ((fsm_curr == FSM_RD_DATA) && (r_tx_cnt >= 6'd32)) spi_tir <= 1'b1;
        else spi_tir <= 1'b0;
    end
    assign ad9680_sdio = (spi_tir == 1'b0) ? spi_mosi : 1'bz;
    always @(posedge sys_clk) begin
        if (sys_rst) ad9680_pwdn <= 1'b1;
        else if (r_cmd_en == 1'b1) ad9680_pwdn <= 1'b0;
        else ad9680_pwdn <= ad9680_pwdn;
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            ad9680_sclk <= 1'b0;
            ad9680_csn  <= 1'b1;
            spi_mosi    <= 1'b1;
        end else begin
            if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) || (fsm_curr == FSM_SFOT_RST))
        begin
                if (ad9680_csn == 1'b0) ad9680_sclk <= ~ad9680_sclk;
                else ad9680_sclk <= 1'b0;
                ad9680_csn <= 1'b0;
            end else begin
                ad9680_sclk <= 1'b0;
                ad9680_csn  <= 1'b1;
            end
            if((fsm_curr == FSM_RD_DATA) || (fsm_curr == FSM_WR_DATA) ||(fsm_curr == FSM_SFOT_RST))
        begin
                case (r_tx_cnt)
                    6'd0: spi_mosi <= r_tx_bit[23];
                    6'd2: spi_mosi <= r_tx_bit[22];
                    6'd4: spi_mosi <= r_tx_bit[21];
                    6'd6: spi_mosi <= r_tx_bit[20];
                    6'd8: spi_mosi <= r_tx_bit[19];
                    6'd10: spi_mosi <= r_tx_bit[18];
                    6'd12: spi_mosi <= r_tx_bit[17];
                    6'd14: spi_mosi <= r_tx_bit[16];
                    6'd16: spi_mosi <= r_tx_bit[15];
                    6'd18: spi_mosi <= r_tx_bit[14];
                    6'd20: spi_mosi <= r_tx_bit[13];
                    6'd22: spi_mosi <= r_tx_bit[12];
                    6'd24: spi_mosi <= r_tx_bit[11];
                    6'd26: spi_mosi <= r_tx_bit[10];
                    6'd28: spi_mosi <= r_tx_bit[9];
                    6'd30: spi_mosi <= r_tx_bit[8];
                    6'd32: spi_mosi <= r_tx_bit[7];
                    6'd34: spi_mosi <= r_tx_bit[6];
                    6'd36: spi_mosi <= r_tx_bit[5];
                    6'd38: spi_mosi <= r_tx_bit[4];
                    6'd40: spi_mosi <= r_tx_bit[3];
                    6'd42: spi_mosi <= r_tx_bit[2];
                    6'd44: spi_mosi <= r_tx_bit[1];
                    6'd46: spi_mosi <= r_tx_bit[0];
                    default: spi_mosi <= spi_mosi;
                endcase
            end else begin
                spi_mosi <= 1'b1;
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
                    6'd33:   status_reg <= {ad9680_sdio, status_reg[6:0]};
                    6'd35:   status_reg <= {status_reg[7], ad9680_sdio, status_reg[5:0]};
                    6'd37:   status_reg <= {status_reg[7:6], ad9680_sdio, status_reg[4:0]};
                    6'd39:   status_reg <= {status_reg[7:5], ad9680_sdio, status_reg[3:0]};
                    6'd41:   status_reg <= {status_reg[7:4], ad9680_sdio, status_reg[2:0]};
                    6'd43:   status_reg <= {status_reg[7:3], ad9680_sdio, status_reg[1:0]};
                    6'd45:   status_reg <= {status_reg[7:2], ad9680_sdio, status_reg[0]};
                    6'd47:   status_reg <= {status_reg[7:1], ad9680_sdio};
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
