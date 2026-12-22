module pipeline (
    input             clk,
    input             reset_n,
    output reg        hann,
    output     [ 7:0] bin,
    output     [63:0] spectrum,
    output            valid,
    output            last
);
    reg [ 7:0] idx;
    reg [ 2:0] state;
    reg [31:0] pair;
    always @(posedge clk) begin
        case (idx)
            8'd0:   pair = 32'h00000000;
            8'd1:   pair = 32'h13850005;
            8'd2:   pair = 32'h237f0014;
            8'd3:   pair = 32'h2d05002c;
            8'd4:   pair = 32'h2e5e004f;
            8'd5:   pair = 32'h274b007b;
            8'd6:   pair = 32'h191400b1;
            8'd7:   pair = 32'h064f00f1;
            8'd8:   pair = 32'hf265013b;
            8'd9:   pair = 32'he0f3018e;
            8'd10:  pair = 32'hd52501eb;
            8'd11:  pair = 32'hd1210251;
            8'd12:  pair = 32'hd5a002c1;
            8'd13:  pair = 32'he1d2033b;
            8'd14:  pair = 32'hf37f03be;
            8'd15:  pair = 32'h0772044a;
            8'd16:  pair = 32'h1a0b04df;
            8'd17:  pair = 32'h27e8057e;
            8'd18:  pair = 32'h2e860625;
            8'd19:  pair = 32'h2cb006d5;
            8'd20:  pair = 32'h22bb078f;
            8'd21:  pair = 32'h12780850;
            8'd22:  pair = 32'hfeda091b;
            8'd23:  pair = 32'heb7109ee;
            8'd24:  pair = 32'hdbc40ac9;
            8'd25:  pair = 32'hd2ac0bad;
            8'd26:  pair = 32'hd1d10c98;
            8'd27:  pair = 32'hd9590d8c;
            8'd28:  pair = 32'he7e70e87;
            8'd29:  pair = 32'hfad50f8a;
            8'd30:  pair = 32'h0eb41094;
            8'd31:  pair = 32'h1fe711a6;
            8'd32:  pair = 32'h2b4f12bf;
            8'd33:  pair = 32'h2ed813df;
            8'd34:  pair = 32'h29df1505;
            8'd35:  pair = 32'h1d4a1632;
            8'd36:  pair = 32'h0b641766;
            8'd37:  pair = 32'hf76c18a0;
            8'd38:  pair = 32'he50219e0;
            8'd39:  pair = 32'hd7801b26;
            8'd40:  pair = 32'hd15a1c72;
            8'd41:  pair = 32'hd3ad1dc3;
            8'd42:  pair = 32'hde0d1f19;
            8'd43:  pair = 32'hee982074;
            8'd44:  pair = 32'h024d21d5;
            8'd45:  pair = 32'h1596233a;
            8'd46:  pair = 32'h24f424a3;
            8'd47:  pair = 32'h2d9b2611;
            8'd48:  pair = 32'h2df92782;
            8'd49:  pair = 32'h25fd28f7;
            8'd50:  pair = 32'h171b2a70;
            8'd51:  pair = 32'h04062bed;
            8'd52:  pair = 32'hf0352d6c;
            8'd53:  pair = 32'hdf432eee;
            8'd54:  pair = 32'hd4443073;
            8'd55:  pair = 32'hd13731fa;
            8'd56:  pair = 32'hd6a93384;
            8'd57:  pair = 32'he39e350f;
            8'd58:  pair = 32'hf5bb369c;
            8'd59:  pair = 32'h09b5382a;
            8'd60:  pair = 32'h1bec39ba;
            8'd61:  pair = 32'h29113b4b;
            8'd62:  pair = 32'h2ebf3cdc;
            8'd63:  pair = 32'h2bf03e6e;
            8'd64:  pair = 32'h21254000;
            8'd65:  pair = 32'h10554192;
            8'd66:  pair = 32'hfc8d4324;
            8'd67:  pair = 32'he96644b5;
            8'd68:  pair = 32'hda5a4646;
            8'd69:  pair = 32'hd22447d6;
            8'd70:  pair = 32'hd2444964;
            8'd71:  pair = 32'hdab24af1;
            8'd72:  pair = 32'he9e74c7c;
            8'd73:  pair = 32'hfd204e06;
            8'd74:  pair = 32'h10df4f8d;
            8'd75:  pair = 32'h218d5112;
            8'd76:  pair = 32'h2c235294;
            8'd77:  pair = 32'h2eb45413;
            8'd78:  pair = 32'h28c95590;
            8'd79:  pair = 32'h1b765709;
            8'd80:  pair = 32'h0925587e;
            8'd81:  pair = 32'hf52b59ef;
            8'd82:  pair = 32'he3295b5d;
            8'd83:  pair = 32'hd6645cc6;
            8'd84:  pair = 32'hd12e5e2b;
            8'd85:  pair = 32'hd47a5f8c;
            8'd86:  pair = 32'hdfae60e7;
            8'd87:  pair = 32'hf0c0623d;
            8'd88:  pair = 32'h0498638e;
            8'd89:  pair = 32'h179a64da;
            8'd90:  pair = 32'h26536620;
            8'd91:  pair = 32'h2e156760;
            8'd92:  pair = 32'h2d78689a;
            8'd93:  pair = 32'h249969ce;
            8'd94:  pair = 32'h15136afb;
            8'd95:  pair = 32'h01ba6c21;
            8'd96:  pair = 32'hee106d41;
            8'd97:  pair = 32'hdda86e5a;
            8'd98:  pair = 32'hd37e6f6c;
            8'd99:  pair = 32'hd1697076;
            8'd100: pair = 32'hd7cb7179;
            8'd101: pair = 32'he57b7274;
            8'd102: pair = 32'hf7fc7368;
            8'd103: pair = 32'h0bf27453;
            8'd104: pair = 32'h1dbd7537;
            8'd105: pair = 32'h2a207612;
            8'd106: pair = 32'h2edc76e5;
            8'd107: pair = 32'h2b1577b0;
            8'd108: pair = 32'h1f7b7871;
            8'd109: pair = 32'h0e28792b;
            8'd110: pair = 32'hfa4379db;
            8'd111: pair = 32'he7697a82;
            8'd112: pair = 32'hd9067b21;
            8'd113: pair = 32'hd1b87bb6;
            8'd114: pair = 32'hd2d37c42;
            8'd115: pair = 32'hdc227cc5;
            8'd116: pair = 32'hebf57d3f;
            8'd117: pair = 32'hff6d7daf;
            8'd118: pair = 32'h12ff7e15;
            8'd119: pair = 32'h231e7e72;
            8'd120: pair = 32'h2cdb7ec5;
            8'd121: pair = 32'h2e737f0f;
            8'd122: pair = 32'h279a7f4f;
            8'd123: pair = 32'h19907f85;
            8'd124: pair = 32'h06e17fb1;
            8'd125: pair = 32'hf2f27fd4;
            8'd126: pair = 32'he1627fec;
            8'd127: pair = 32'hd5627ffb;
            8'd128: pair = 32'hd1208000;
            8'd129: pair = 32'hd5627ffb;
            8'd130: pair = 32'he1627fec;
            8'd131: pair = 32'hf2f27fd4;
            8'd132: pair = 32'h06e17fb1;
            8'd133: pair = 32'h19907f85;
            8'd134: pair = 32'h279a7f4f;
            8'd135: pair = 32'h2e737f0f;
            8'd136: pair = 32'h2cdb7ec5;
            8'd137: pair = 32'h231e7e72;
            8'd138: pair = 32'h12ff7e15;
            8'd139: pair = 32'hff6d7daf;
            8'd140: pair = 32'hebf57d3f;
            8'd141: pair = 32'hdc227cc5;
            8'd142: pair = 32'hd2d37c42;
            8'd143: pair = 32'hd1b87bb6;
            8'd144: pair = 32'hd9067b21;
            8'd145: pair = 32'he7697a82;
            8'd146: pair = 32'hfa4379db;
            8'd147: pair = 32'h0e28792b;
            8'd148: pair = 32'h1f7b7871;
            8'd149: pair = 32'h2b1577b0;
            8'd150: pair = 32'h2edc76e5;
            8'd151: pair = 32'h2a207612;
            8'd152: pair = 32'h1dbd7537;
            8'd153: pair = 32'h0bf27453;
            8'd154: pair = 32'hf7fc7368;
            8'd155: pair = 32'he57b7274;
            8'd156: pair = 32'hd7cb7179;
            8'd157: pair = 32'hd1697076;
            8'd158: pair = 32'hd37e6f6c;
            8'd159: pair = 32'hdda86e5a;
            8'd160: pair = 32'hee106d41;
            8'd161: pair = 32'h01ba6c21;
            8'd162: pair = 32'h15136afb;
            8'd163: pair = 32'h249969ce;
            8'd164: pair = 32'h2d78689a;
            8'd165: pair = 32'h2e156760;
            8'd166: pair = 32'h26536620;
            8'd167: pair = 32'h179a64da;
            8'd168: pair = 32'h0498638e;
            8'd169: pair = 32'hf0c0623d;
            8'd170: pair = 32'hdfae60e7;
            8'd171: pair = 32'hd47a5f8c;
            8'd172: pair = 32'hd12e5e2b;
            8'd173: pair = 32'hd6645cc6;
            8'd174: pair = 32'he3295b5d;
            8'd175: pair = 32'hf52b59ef;
            8'd176: pair = 32'h0925587e;
            8'd177: pair = 32'h1b765709;
            8'd178: pair = 32'h28c95590;
            8'd179: pair = 32'h2eb45413;
            8'd180: pair = 32'h2c235294;
            8'd181: pair = 32'h218d5112;
            8'd182: pair = 32'h10df4f8d;
            8'd183: pair = 32'hfd204e06;
            8'd184: pair = 32'he9e74c7c;
            8'd185: pair = 32'hdab24af1;
            8'd186: pair = 32'hd2444964;
            8'd187: pair = 32'hd22447d6;
            8'd188: pair = 32'hda5a4646;
            8'd189: pair = 32'he96644b5;
            8'd190: pair = 32'hfc8d4324;
            8'd191: pair = 32'h10554192;
            8'd192: pair = 32'h21254000;
            8'd193: pair = 32'h2bf03e6e;
            8'd194: pair = 32'h2ebf3cdc;
            8'd195: pair = 32'h29113b4b;
            8'd196: pair = 32'h1bec39ba;
            8'd197: pair = 32'h09b5382a;
            8'd198: pair = 32'hf5bb369c;
            8'd199: pair = 32'he39e350f;
            8'd200: pair = 32'hd6a93384;
            8'd201: pair = 32'hd13731fa;
            8'd202: pair = 32'hd4443073;
            8'd203: pair = 32'hdf432eee;
            8'd204: pair = 32'hf0352d6c;
            8'd205: pair = 32'h04062bed;
            8'd206: pair = 32'h171b2a70;
            8'd207: pair = 32'h25fd28f7;
            8'd208: pair = 32'h2df92782;
            8'd209: pair = 32'h2d9b2611;
            8'd210: pair = 32'h24f424a3;
            8'd211: pair = 32'h1596233a;
            8'd212: pair = 32'h024d21d5;
            8'd213: pair = 32'hee982074;
            8'd214: pair = 32'hde0d1f19;
            8'd215: pair = 32'hd3ad1dc3;
            8'd216: pair = 32'hd15a1c72;
            8'd217: pair = 32'hd7801b26;
            8'd218: pair = 32'he50219e0;
            8'd219: pair = 32'hf76c18a0;
            8'd220: pair = 32'h0b641766;
            8'd221: pair = 32'h1d4a1632;
            8'd222: pair = 32'h29df1505;
            8'd223: pair = 32'h2ed813df;
            8'd224: pair = 32'h2b4f12bf;
            8'd225: pair = 32'h1fe711a6;
            8'd226: pair = 32'h0eb41094;
            8'd227: pair = 32'hfad50f8a;
            8'd228: pair = 32'he7e70e87;
            8'd229: pair = 32'hd9590d8c;
            8'd230: pair = 32'hd1d10c98;
            8'd231: pair = 32'hd2ac0bad;
            8'd232: pair = 32'hdbc40ac9;
            8'd233: pair = 32'heb7109ee;
            8'd234: pair = 32'hfeda091b;
            8'd235: pair = 32'h12780850;
            8'd236: pair = 32'h22bb078f;
            8'd237: pair = 32'h2cb006d5;
            8'd238: pair = 32'h2e860625;
            8'd239: pair = 32'h27e8057e;
            8'd240: pair = 32'h1a0b04df;
            8'd241: pair = 32'h0772044a;
            8'd242: pair = 32'hf37f03be;
            8'd243: pair = 32'he1d2033b;
            8'd244: pair = 32'hd5a002c1;
            8'd245: pair = 32'hd1210251;
            8'd246: pair = 32'hd52501eb;
            8'd247: pair = 32'he0f3018e;
            8'd248: pair = 32'hf265013b;
            8'd249: pair = 32'h064f00f1;
            8'd250: pair = 32'h191400b1;
            8'd251: pair = 32'h274b007b;
            8'd252: pair = 32'h2e5e004f;
            8'd253: pair = 32'h2d05002c;
            8'd254: pair = 32'h237f0014;
            8'd255: pair = 32'h13850005;
        endcase
    end
    // A signed test sample and an unsigned Q1.15 periodic Hann coefficient.
    wire signed [15:0] sample = pair[31:16];
    wire signed [16:0] weight = hann ? {1'b0, pair[15:0]} : 17'sd32768;
    reg signed  [32:0] product;
    always @(posedge clk) product <= sample * weight;
    wire signed [15:0] value = product[30:15];
    reg [15:0] magnitude;
    reg signbit;
    always @(posedge clk) begin
        signbit   <= value[15];
        magnitude <= value[15] ? -value : value;
    end
    integer j;
    reg [7:0] exponent;
    reg [22:0] fraction;
    reg [31:0] fp;
    always @* begin
        exponent = 0;
        fraction = 0;
        for (j = 0; j < 16; j = j + 1)
        if (magnitude[j]) begin
            exponent = 127 + j;
            fraction = magnitude << (23 - j);
        end
    end
    always @(posedge clk) fp <= {signbit, exponent, fraction};
    wire configured, ready;
    xfft fft (
        .aclk                (clk),
        .aresetn             (reset_n),
        .s_axis_config_tdata (24'd1),
        .s_axis_config_tvalid(state == 0 && reset_n),
        .s_axis_config_tready(configured),
        .s_axis_data_tdata   ({32'b0, fp}),
        .s_axis_data_tvalid  (state == 5),
        .s_axis_data_tlast   (idx == 255),
        .s_axis_data_tready  (ready),
        .m_axis_data_tready  (1'b1),
        .m_axis_data_tdata   (spectrum),
        .m_axis_data_tvalid  (valid),
        .m_axis_data_tuser   (bin),
        .m_axis_data_tlast   (last)
    );
    // Four cycles for ROM, product, magnitude and conversion. Hold until accepted.
    always @(posedge clk) begin
        if (!reset_n) begin
            state <= 0;
            idx   <= 0;
            hann  <= 0;
        end else
            case (state)
                0: if (configured) state <= 1;
                5:
                if (ready) begin
                    idx   <= idx + 1'b1;
                    state <= idx == 255 ? 6 : 1;
                end
                6:
                if (valid && last) begin
                    hann  <= !hann;
                    state <= 0;
                end
                default: state <= state + 1'b1;
            endcase
    end
endmodule
