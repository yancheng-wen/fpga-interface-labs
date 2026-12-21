`timescale 1ns / 1ps
// Profile qualified by live V1.1 LMK readback and FPGA meters on 2026-10-11.
// 100 MHz CLKin1 locks the populated 50 MHz VCXO; CLKin0 is direct SYSREF.
module lmk_clock_control #(
    parameter CLOCK_HZ = 100000000
) (
    input  wire       clk,
    input  wire       rst_n,
    output wire       csn,
    output wire       sclk,
    inout  wire       sdio,
    output reg        ready = 0,
    output reg  [7:0] error = 0,
    output reg  [7:0] lock1 = 0,
    lock2 = 0
);

    reg [31:0] delay_count = 0;
    reg [ 3:0] state = 0;
    reg [ 7:0] index = 0;
    reg start = 0, wr = 0;
    reg  [12:0] address = 0;
    reg  [ 7:0] data = 0;
    wire [ 7:0] rd;
    wire busy, done, sd_o, sd_oe;
    assign sdio = sd_oe ? sd_o : 1'bz;
    ad9625_spi_master #(
        .SYS_CLK_HZ (CLOCK_HZ),
        .SPI_SCLK_HZ(100000)
    ) u_spi (
        .clk        (clk),
        .rst_n      (rst_n),
        .start      (start),
        .write_nread(wr),
        .address    (address),
        .write_data (data),
        .read_data  (rd),
        .busy       (busy),
        .done       (done),
        .spi_csb    (csn),
        .spi_sclk   (sclk),
        .spi_sdio_o (sd_o),
        .spi_sdio_oe(sd_oe),
        .spi_sdio_i (sdio)
    );
    reg [23:0] rom;

    always @* begin
        rom = 0;
        case (index)
            8'd0:   rom = 24'h000080;
            8'd1:   rom = 24'h000000;
            8'd2:   rom = 24'h010061;
            8'd3:   rom = 24'h010155;
            8'd4:   rom = 24'h010255;
            8'd5:   rom = 24'h010302;
            8'd6:   rom = 24'h010420;
            8'd7:   rom = 24'h010500;
            8'd8:   rom = 24'h010670;
            8'd9:   rom = 24'h010722;
            8'd10:  rom = 24'h010870;
            8'd11:  rom = 24'h010955;
            8'd12:  rom = 24'h010A55;
            8'd13:  rom = 24'h010B00;
            8'd14:  rom = 24'h010C00;
            8'd15:  rom = 24'h010D00;
            8'd16:  rom = 24'h010E79;
            8'd17:  rom = 24'h010F00;
            8'd18:  rom = 24'h011061;
            8'd19:  rom = 24'h011155;
            8'd20:  rom = 24'h011255;
            8'd21:  rom = 24'h011302;
            8'd22:  rom = 24'h011420;
            8'd23:  rom = 24'h011500;
            8'd24:  rom = 24'h011670;
            8'd25:  rom = 24'h011722;
            8'd26:  rom = 24'h011870;
            8'd27:  rom = 24'h011955;
            8'd28:  rom = 24'h011A55;
            8'd29:  rom = 24'h011B00;
            8'd30:  rom = 24'h011C20;
            8'd31:  rom = 24'h011D00;
            8'd32:  rom = 24'h011E70;
            8'd33:  rom = 24'h011F22;
            8'd34:  rom = 24'h012070;
            8'd35:  rom = 24'h012155;
            8'd36:  rom = 24'h012255;
            8'd37:  rom = 24'h012300;
            8'd38:  rom = 24'h012400;
            8'd39:  rom = 24'h012500;
            8'd40:  rom = 24'h012679;
            8'd41:  rom = 24'h012700;
            8'd42:  rom = 24'h012870;
            8'd43:  rom = 24'h012955;
            8'd44:  rom = 24'h012A55;
            8'd45:  rom = 24'h012B00;
            8'd46:  rom = 24'h012C00;
            8'd47:  rom = 24'h012D00;
            8'd48:  rom = 24'h012E70;
            8'd49:  rom = 24'h012F22;
            8'd50:  rom = 24'h013070;
            8'd51:  rom = 24'h013155;
            8'd52:  rom = 24'h013255;
            8'd53:  rom = 24'h013300;
            8'd54:  rom = 24'h013400;
            8'd55:  rom = 24'h013500;
            8'd56:  rom = 24'h013671;
            8'd57:  rom = 24'h013702;
            8'd58:  rom = 24'h013800;
            8'd59:  rom = 24'h013904;
            8'd60:  rom = 24'h013A00;
            8'd61:  rom = 24'h013B80;
            8'd62:  rom = 24'h013C00;
            8'd63:  rom = 24'h013D08;
            8'd64:  rom = 24'h013E00;
            8'd65:  rom = 24'h013F00;
            8'd66:  rom = 24'h014000;
            8'd67:  rom = 24'h014100;
            8'd68:  rom = 24'h014200;
            8'd69:  rom = 24'h014390;
            8'd70:  rom = 24'h0144FF;
            8'd71:  rom = 24'h01457F;
            8'd72:  rom = 24'h014618;
            8'd73:  rom = 24'h014718;
            8'd74:  rom = 24'h014802;
            8'd75:  rom = 24'h014902;
            8'd76:  rom = 24'h014A02;
            8'd77:  rom = 24'h014B00;
            8'd78:  rom = 24'h014C00;
            8'd79:  rom = 24'h014D00;
            8'd80:  rom = 24'h014EC0;
            8'd81:  rom = 24'h014F7F;
            8'd82:  rom = 24'h015000;
            8'd83:  rom = 24'h015102;
            8'd84:  rom = 24'h015200;
            8'd85:  rom = 24'h015300;
            8'd86:  rom = 24'h015401;
            8'd87:  rom = 24'h015500;
            8'd88:  rom = 24'h015664;
            8'd89:  rom = 24'h015700;
            8'd90:  rom = 24'h015801;
            8'd91:  rom = 24'h015900;
            8'd92:  rom = 24'h015A32;
            8'd93:  rom = 24'h015B14;
            8'd94:  rom = 24'h015C04;
            8'd95:  rom = 24'h015D00;
            8'd96:  rom = 24'h015E00;
            8'd97:  rom = 24'h015F0B;
            8'd98:  rom = 24'h016000;
            8'd99:  rom = 24'h016105;
            8'd100: rom = 24'h0162A1;
            8'd101: rom = 24'h016300;
            8'd102: rom = 24'h016400;
            8'd103: rom = 24'h016519;
            8'd104: rom = 24'h0171AA;
            8'd105: rom = 24'h017202;
            8'd106: rom = 24'h017C15;
            8'd107: rom = 24'h017D33;
            8'd108: rom = 24'h016600;
            8'd109: rom = 24'h016700;
            8'd110: rom = 24'h016819;
            8'd111: rom = 24'h016959;
            8'd112: rom = 24'h016A20;
            8'd113: rom = 24'h016B00;
            8'd114: rom = 24'h016C00;
            8'd115: rom = 24'h016D00;
            8'd116: rom = 24'h016E13;
            8'd117: rom = 24'h017300;
            8'd118: rom = 24'h018200;
            8'd119: rom = 24'h018300;
            8'd120: rom = 24'h018400;
            8'd121: rom = 24'h018500;
            8'd122: rom = 24'h018800;
            8'd123: rom = 24'h018900;
            8'd124: rom = 24'h018A00;
            8'd125: rom = 24'h018B00;
            8'd126: rom = 24'h1FFD00;
            8'd127: rom = 24'h1FFE00;
            8'd128: rom = 24'h1FFF53;
            8'd129: rom = 24'h014310;
        endcase
    end
    reg [12:0] check_address;
    reg [7:0] check_expected;
    reg check_masked;

    always @* begin
        check_address  = 0;
        check_expected = 0;
        check_masked   = 0;
        case (index)
            0: begin
                check_address  = 'h003;
                check_expected = 'h06;
            end
            1: begin
                check_address  = 'h004;
                check_expected = 'hD0;
            end
            2: begin
                check_address  = 'h005;
                check_expected = 'h5B;
            end
            3: begin
                check_address  = 'h100;
                check_expected = 'h61;
            end
            4: begin
                check_address  = 'h110;
                check_expected = 'h61;
            end
            5: begin
                check_address  = 'h118;
                check_expected = 'h70;
            end
            6: begin
                check_address  = 'h128;
                check_expected = 'h70;
            end
            7: begin
                check_address  = 'h130;
                check_expected = 'h70;
            end
            8: begin
                check_address  = 'h139;
                check_expected = 'h04;
            end
            9: begin
                check_address  = 'h147;
                check_expected = 'h18;
            end
            10: begin
                check_address  = 'h162;
                check_expected = 'hA1;
            end
            11: begin
                check_address  = 'h168;
                check_expected = 'h19;
            end
            12: begin
                check_address  = 'h182;
                check_expected = 'h02;
                check_masked   = 1;
            end
            13: begin
                check_address  = 'h183;
                check_expected = 'h02;
                check_masked   = 1;
            end
        endcase
    end
    reg [7:0] mismatches = 0;

    always @(posedge clk) begin
        start <= 0;
        if (!rst_n) begin
            state       <= 0;
            delay_count <= 0;
            index       <= 0;
            ready       <= 0;
            error       <= 0;
            mismatches  <= 0;
            lock1       <= 0;
            lock2       <= 0;
        end else
            case (state)
                0:
                if (delay_count == CLOCK_HZ * 3 - 1) begin
                    index       <= 0;
                    state       <= 1;
                    delay_count <= 0;
                end else delay_count <= delay_count + 1'b1;
                1:
                if (!busy) begin
                    wr      <= 1;
                    address <= rom[20:8];
                    data    <= rom[7:0];
                    start   <= 1;
                    state   <= 2;
                end
                2:
                if (done) begin
                    if (index == 129) begin
                        state       <= 3;
                        delay_count <= 0;
                        index       <= 0;
                    end else begin
                        index <= index + 1'b1;
                        state <= 1;
                    end
                end
                3:
                if (delay_count == CLOCK_HZ / 2 - 1) begin
                    delay_count <= 0;
                    index       <= 0;
                    mismatches  <= 0;
                    state       <= 4;
                end else delay_count <= delay_count + 1'b1;
                4:
                if (!busy) begin
                    wr      <= 0;
                    address <= check_address;
                    start   <= 1;
                    state   <= 5;
                end
                5:
                if (done) begin
                    if (check_masked ? ((rd & 8'h02) != check_expected) : (rd != check_expected))
                        mismatches <= mismatches + 1'b1;
                    if (index == 12) lock1 <= rd;
                    if (index == 13) lock2 <= rd;
                    if (index == 13) begin
                        ready <= (mismatches == 0) && ((rd & 8'h02) == 8'h02);
                        error <= ((mismatches != 0) || ((rd & 8'h02) != 8'h02)) ? 8'h01 : 8'h00;
                        delay_count <= 0;
                        state <= 6;
                    end else begin
                        index <= index + 1'b1;
                        state <= 4;
                    end
                end
                6:
                if (delay_count == CLOCK_HZ / 4 - 1) begin
                    delay_count <= 0;
                    index       <= 0;
                    mismatches  <= 0;
                    state       <= 4;
                end else delay_count <= delay_count + 1'b1;
                default: state <= 0;
            endcase
    end
endmodule
