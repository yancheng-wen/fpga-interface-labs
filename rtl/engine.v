`timescale 1ns / 1ps
// Serial words are shifted MSB first. Change SDIO on falling edges.
module serial_write #(
    parameter BITS = 24,
    HALF = 10
) (
    input                 clk,
    input                 rst,
    input                 start,
    input      [BITS-1:0] word,
    output reg            cs,
    output reg            sclk,
    output                sdio,
    output reg            done
);
    reg [BITS-1:0] sh;
    reg [5:0] left;
    integer ticks;
    assign sdio = sh[BITS-1];

    always @(posedge clk) begin
        done <= 0;
        if (rst) begin
            cs    <= 1;
            sclk  <= 0;
            sh    <= 0;
            left  <= 0;
            ticks <= 0;
        end else if (cs) begin
            if (start) begin
                sh    <= word;
                left  <= BITS;
                cs    <= 0;
                ticks <= HALF - 1;
            end
        end else if (ticks > 0) ticks <= ticks - 1;
        else begin
            ticks <= HALF - 1;
            if (left == 0) begin
                cs   <= 1;
                done <= 1;
            end else if (!sclk) sclk <= 1;
            else begin
                sclk <= 0;
                sh   <= sh << 1;
                left <= left - 1;
            end
        end
    end
endmodule

module profile_writer #(
    parameter HALF = 10,
    WAIT = 1000000
) (
    input             clk,
    input             rst,
    output            cs,
    output            sclk,
    output            sdio,
    output reg        complete,
    output reg [ 7:0] index,
    output reg [23:0] word
);

    always @*
        case (index)
            0: word = 24'h000090;
            1: word = 24'h000080;
            2: word = 24'h000200;
            3: word = 24'h000306;
            4: word = 24'h0004D0;
            5: word = 24'h00055B;
            6: word = 24'h000600;
            7: word = 24'h000C51;
            8: word = 24'h000D04;
            9: word = 24'h010078;
            10: word = 24'h010155;
            11: word = 24'h010255;
            12: word = 24'h010300;
            13: word = 24'h010422;
            14: word = 24'h010500;
            15: word = 24'h0106F9;
            16: word = 24'h010701;
            17: word = 24'h010866;
            18: word = 24'h010955;
            19: word = 24'h010A55;
            20: word = 24'h010B00;
            21: word = 24'h010C22;
            22: word = 24'h010D00;
            23: word = 24'h010EF8;
            24: word = 24'h010F11;
            25: word = 24'h01106F;
            26: word = 24'h011155;
            27: word = 24'h011255;
            28: word = 24'h011300;
            29: word = 24'h011422;
            30: word = 24'h011500;
            31: word = 24'h0116F1;
            32: word = 24'h011711;
            33: word = 24'h01186F;
            34: word = 24'h011955;
            35: word = 24'h011A55;
            36: word = 24'h011B00;
            37: word = 24'h011C22;
            38: word = 24'h011D00;
            39: word = 24'h011EF1;
            40: word = 24'h011F01;
            41: word = 24'h012078;
            42: word = 24'h012155;
            43: word = 24'h012255;
            44: word = 24'h012300;
            45: word = 24'h012422;
            46: word = 24'h012500;
            47: word = 24'h0126F8;
            48: word = 24'h012711;
            49: word = 24'h01287E;
            50: word = 24'h012955;
            51: word = 24'h012A55;
            52: word = 24'h012B00;
            53: word = 24'h012C02;
            54: word = 24'h012D00;
            55: word = 24'h012EF9;
            56: word = 24'h012F01;
            57: word = 24'h013078;
            58: word = 24'h013155;
            59: word = 24'h013255;
            60: word = 24'h013300;
            61: word = 24'h013402;
            62: word = 24'h013500;
            63: word = 24'h0136F9;
            64: word = 24'h013701;
            65: word = 24'h013825;
            66: word = 24'h013900;
            67: word = 24'h013A00;
            68: word = 24'h013BC0;
            69: word = 24'h013C00;
            70: word = 24'h013D08;
            71: word = 24'h013E03;
            72: word = 24'h013F00;
            73: word = 24'h014085;
            74: word = 24'h014100;
            75: word = 24'h014200;
            76: word = 24'h014301;
            77: word = 24'h0144FF;
            78: word = 24'h01457F;
            79: word = 24'h014600;
            80: word = 24'h01470B;
            81: word = 24'h01480B;
            82: word = 24'h01494B;
            83: word = 24'h014A02;
            84: word = 24'h014B36;
            85: word = 24'h014C00;
            86: word = 24'h014D00;
            87: word = 24'h014EC0;
            88: word = 24'h014F7F;
            89: word = 24'h015043;
            90: word = 24'h015102;
            91: word = 24'h015200;
            92: word = 24'h015300;
            93: word = 24'h015401;
            94: word = 24'h015500;
            95: word = 24'h015601;
            96: word = 24'h015700;
            97: word = 24'h01580A;
            98: word = 24'h015900;
            99: word = 24'h015A00;
            100: word = 24'h015BD4;
            101: word = 24'h015C20;
            102: word = 24'h015D00;
            103: word = 24'h015E00;
            104: word = 24'h015F0B;
            105: word = 24'h016000;
            106: word = 24'h016101;
            107: word = 24'h0162A4;
            108: word = 24'h016300;
            109: word = 24'h016400;
            110: word = 24'h016508;
            111: word = 24'h0171AA;
            112: word = 24'h017202;
            113: word = 24'h017C15;
            114: word = 24'h017D33;
            115: word = 24'h016600;
            116: word = 24'h016700;
            117: word = 24'h01680F;
            118: word = 24'h016959;
            119: word = 24'h016A20;
            120: word = 24'h016B00;
            121: word = 24'h016C00;
            122: word = 24'h016D00;
            123: word = 24'h016E13;
            124: word = 24'h017300;
            125: word = 24'h018200;
            126: word = 24'h018300;
            127: word = 24'h018400;
            128: word = 24'h018500;
            129: word = 24'h018800;
            130: word = 24'h018900;
            default: word = 0;
        endcase
    reg [23:0] timer;
    reg busy;
    wire done;
    wire start = !rst && !complete && !busy && timer == 0;
    serial_write #(
        .HALF(HALF)
    ) tx (
        clk,
        rst,
        start,
        word,
        cs,
        sclk,
        sdio,
        done
    );

    always @(posedge clk)
        if (rst) begin
            timer    <= WAIT;
            complete <= 0;
            index    <= 0;
            busy     <= 0;
        end else if (start) busy <= 1;
        else if (done) begin
            busy  <= 0;
            timer <= HALF;
            if (index == 130) complete <= 1;
            else index <= index + 1'b1;
        end else if (timer != 0) timer <= timer - 1'b1;
endmodule

module adc_cfg (
    input  clk,
    input  rst,
    input  aligned,
    output cs,
    output sclk,
    output din,
    output test_on,
    output stream
);
    reg [4:0] index = 0;
    reg [15:0] word;
    reg [19:0] timer = 0;
    reg busy = 0;
    wire done;
    assign test_on = index == 18;
    assign stream  = index == 20;
    wire start = !rst && !busy && !stream && (!test_on || aligned) && timer == 0;
    serial_write #(
        .BITS(16),
        .HALF(50)
    ) tx (
        clk,
        rst,
        start,
        word,
        cs,
        sclk,
        din,
        done
    );

    always @*
        case (index)
            0: word = 16'h0000;
            1: word = 16'h0100;
            2: word = 16'h0303;
            3: word = 16'h2503;
            4: word = 16'h2900;
            5: word = 16'h2b03;
            6: word = 16'h3D00;
            7: word = 16'h3F00;
            8: word = 16'h4000;
            9: word = 16'h4208;
            10: word = 16'h4A01;
            11: word = 16'h5801;
            12: word = 16'h0240;
            13: word = 16'hD581;
            14: word = 16'hD70C;
            15: word = 16'hD820;
            16: word = 16'h3F2A;
            17: word = 16'h40A8;
            18: word = 16'h2500;
            19: word = 16'h2b00;
            default: word = 0;
        endcase

    always @(posedge clk)
        if (rst) begin
            index <= 0;
            timer <= 100000;
            busy  <= 0;
        end else if (start) busy <= 1;
        else if (done) begin
            busy  <= 0;
            index <= index + 1'b1;
            timer <= 1000;
        end else if (timer != 0) timer <= timer - 1'b1;
endmodule

// Scan the common delay, retain the widest consecutive passing interval.
module scan (
    input             clk,
    input             enable,
    input      [11:0] a,
    input      [11:0] b,
    output reg [ 4:0] tap,
    output reg [ 5:0] width,
    output reg        finished,
    output reg        good
);
    reg [5:0] age, span;
    reg [4:0] best;
    reg [11:0] pa, pb;
    reg mismatch;
    wire ok = ((a == 12'haaa && pa == 12'h555) || (a == 12'h555 && pa == 12'haaa)) &&
              ((b == 12'haaa && pb == 12'h555) || (b == 12'h555 && pb == 12'haaa));
    wire pass = ok && !mismatch;
    wire better = pass && span + 1 > width;
    wire [4:0] center = tap - span[5:1];

    always @(posedge clk) begin
        pa <= a;
        pb <= b;
        if (!enable) begin
            tap      <= 0;
            age      <= 0;
            span     <= 0;
            best     <= 0;
            width    <= 0;
            finished <= 0;
            good     <= 0;
            mismatch <= 0;
        end else if (!finished) begin
            age <= age + 1'b1;
            if (age >= 12 && !ok) mismatch <= 1;
            if (age == 31) begin
                age      <= 0;
                mismatch <= 0;
                span     <= pass ? span + 1'b1 : 0;
                if (better) begin
                    width <= span + 1'b1;
                    best  <= center;
                end
                if (tap == 31) begin
                    finished <= 1;
                    good     <= pass || width != 0;
                    tap      <= better ? center : best;
                end else tap <= tap + 1'b1;
            end
        end
    end
endmodule
