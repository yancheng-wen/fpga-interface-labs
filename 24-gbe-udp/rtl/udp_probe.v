`timescale 1ns / 1ps
// Fixed 32-byte UDP probe on an isolated gigabit link.
// GMII includes preamble and FCS. Payload starts at frame byte 42.
module udp_probe #(
    parameter GAP = 125000
) (
    input             clk,
    input             rst,
    input      [ 7:0] rx,
    input             dv,
    input             err,
    output reg [ 7:0] tx,
    output reg        en,
    output reg [31:0] seq,
    output reg [15:0] good_count,
    output reg [15:0] bad_count,
    output reg [31:0] returned
);

    function [31:0] crc_byte;
        input [31:0] current;
        input [7:0] value;
        integer k;
        reg [31:0] c;
        begin
            c = current ^ {24'd0, value};
            for (k = 0; k < 8; k = k + 1) c = (c >> 1) ^ (c[0] ? 32'hedb88320 : 0);
            crc_byte = c;
        end
    endfunction

    function [7:0] header;
        input [6:0] index;
        begin
            case (index)
                7'd0: header = 8'h02;
                7'd1: header = 8'h00;
                7'd2: header = 8'h00;
                7'd3: header = 8'h00;
                7'd4: header = 8'h00;
                7'd5: header = 8'h01;
                7'd6: header = 8'h02;
                7'd7: header = 8'h00;
                7'd8: header = 8'h00;
                7'd9: header = 8'h00;
                7'd10: header = 8'h00;
                7'd11: header = 8'h02;
                7'd12: header = 8'h08;
                7'd13: header = 8'h00;
                7'd14: header = 8'h45;
                7'd15: header = 8'h00;
                7'd16: header = 8'h00;
                7'd17: header = 8'h3c;
                7'd18: header = 8'h00;
                7'd19: header = 8'h00;
                7'd20: header = 8'h40;
                7'd21: header = 8'h00;
                7'd22: header = 8'h40;
                7'd23: header = 8'h11;
                7'd24: header = 8'ha5;
                7'd25: header = 8'h5d;
                7'd26: header = 8'hc0;
                7'd27: header = 8'ha8;
                7'd28: header = 8'h0a;
                7'd29: header = 8'h02;
                7'd30: header = 8'hc0;
                7'd31: header = 8'ha8;
                7'd32: header = 8'h0a;
                7'd33: header = 8'h01;
                7'd34: header = 8'h13;
                7'd35: header = 8'h88;
                7'd36: header = 8'h13;
                7'd37: header = 8'h89;
                7'd38: header = 8'h00;
                7'd39: header = 8'h28;
                7'd40: header = 8'h00;
                7'd41: header = 8'h00;
                default: header = 0;
            endcase
        end
    endfunction
    reg [6:0] position;
    reg arp_pending, arp_active, rx_fault;
    wire arp_match;
    wire [7:0] arp_data;
    reg in_frame, invalid;
    reg [6:0] offset;
    reg [31:0] rx_crc, rx_seq;
    wire arp_ok = !dv && in_frame && !rx_fault && !err && arp_match &&
                  offset == 64 && rx_crc == 32'hdebb20e3;
    arp_peer peer (
        .clk     (clk),
        .start   (dv && !in_frame && rx == 8'hd5),
        .take    (dv && in_frame),
        .offset  (offset),
        .data    (rx),
        .tx_index(position - 7'd8),
        .match   (arp_match),
        .reply   (arp_data)
    );

    // Serialize one frame, then leave an interframe gap.

    reg [31:0] pause_count, tx_crc;
    reg [7:0] octet;

    always @* begin
        if (position < 7) octet = 8'h55;
        else if (position == 7) octet = 8'hd5;
        else if (arp_active) octet = position < 68 ? arp_data : ~tx_crc[7:0];
        else if (position < 50) octet = header(position - 8);
        else if (position < 54) octet = seq[31-(position[1:0]^2'b10)*8-:8];
        else if (position < 82) octet = position - 54;
        else octet = ~tx_crc[7:0];
    end

    always @(posedge clk) begin
        en <= 0;
        if (arp_ok) arp_pending <= 1;
        if (rst) begin
            arp_pending <= 0;
            arp_active  <= 0;
            pause_count <= GAP;
            position    <= 0;
            seq         <= 0;
            tx_crc      <= 32'hffffffff;
            tx          <= 0;
        end else if (pause_count != 0) pause_count <= pause_count - 1;
        else begin
            if (position == 0) begin
                arp_active <= arp_pending;
                if (!arp_ok) arp_pending <= 0;
            end
            en <= 1;
            tx <= octet;
            if (position < 8) tx_crc <= 32'hffffffff;
            else if (position < (arp_active ? 68 : 82)) tx_crc <= crc_byte(tx_crc, octet);
            else tx_crc <= tx_crc >> 8;
            if (position == (arp_active ? 71 : 85)) begin
                if (!arp_active) seq <= seq + 1;
                position    <= 0;
                pause_count <= GAP;
            end else position <= position + 1;
        end
    end
    // Search for SFD, then check DA, SA, IPv4, UDP, test bytes and CRC residue.

    function [7:0] expected;
        input [6:0] n;
        begin
            case (n)
                7'd0: expected = 8'h02;
                7'd1: expected = 8'h00;
                7'd2: expected = 8'h00;
                7'd3: expected = 8'h00;
                7'd4: expected = 8'h00;
                7'd5: expected = 8'h02;
                7'd6: expected = 8'h02;
                7'd7: expected = 8'h00;
                7'd8: expected = 8'h00;
                7'd9: expected = 8'h00;
                7'd10: expected = 8'h00;
                7'd11: expected = 8'h01;
                7'd12: expected = 8'h08;
                7'd13: expected = 8'h00;
                7'd14: expected = 8'h45;
                7'd15: expected = 8'h00;
                7'd16: expected = 8'h00;
                7'd17: expected = 8'h3c;
                7'd18: expected = 8'h12;
                7'd19: expected = 8'h34;
                7'd20: expected = 8'h40;
                7'd21: expected = 8'h00;
                7'd22: expected = 8'h40;
                7'd23: expected = 8'h11;
                7'd24: expected = 8'h93;
                7'd25: expected = 8'h29;
                7'd26: expected = 8'hc0;
                7'd27: expected = 8'ha8;
                7'd28: expected = 8'h0a;
                7'd29: expected = 8'h01;
                7'd30: expected = 8'hc0;
                7'd31: expected = 8'ha8;
                7'd32: expected = 8'h0a;
                7'd33: expected = 8'h02;
                7'd34: expected = 8'h13;
                7'd35: expected = 8'h89;
                7'd36: expected = 8'h13;
                7'd37: expected = 8'h88;
                7'd38: expected = 8'h00;
                7'd39: expected = 8'h28;
                7'd40: expected = 8'h00;
                7'd41: expected = 8'h00;
                default: expected = n - 46;
            endcase
        end
    endfunction
    // Accumulate the 10 network-order header words including the checksum.
    reg  [19:0] header_sum;
    reg  [ 7:0] high_byte;
    wire [16:0] folded = {1'b0, header_sum[15:0]} + header_sum[19:16];
    always @(posedge clk) begin
        if (!dv || !in_frame) header_sum <= 0;
        else if (offset >= 14 && offset < 34) begin
            if (!offset[0]) high_byte <= rx;
            else header_sum <= header_sum + {high_byte, rx};
        end
    end
    wire skip = (offset >= 18 && offset <= 25) || (offset >= 40 && offset <= 45) || offset >= 74;

    always @(posedge clk) begin
        if (rst) begin
            in_frame   <= 0;
            good_count <= 0;
            bad_count  <= 0;
            returned   <= 0;
        end else if (!dv) begin
            if (in_frame) begin
                if (arp_ok) begin
                    // Queue an ARP reply without advancing UDP counters.
                end else if (!invalid && folded==17'h0ffff && !err && offset == 78 && rx_crc == 32'hdebb20e3) begin
                    good_count <= good_count + 1;
                    returned   <= rx_seq;
                end else bad_count <= bad_count + 1;
            end
            in_frame <= 0;
        end else if (!in_frame) begin
            if (rx == 8'hd5) begin
                in_frame <= 1;
                offset   <= 0;
                rx_fault <= err;
                invalid  <= err;
                rx_crc   <= 32'hffffffff;
                rx_seq   <= 0;
            end
        end else begin
            if (err) rx_fault <= 1;
            if (offset < 79) offset <= offset + 1;
            rx_crc <= crc_byte(rx_crc, rx);
            if (!skip && rx != expected(offset)) invalid <= 1;
            // Require UDP and reject IPv4 fragments. The host chooses ID, TTL and checksum.
            if (err || (offset == 23 && rx != 17) ||
        (offset == 20 && (rx & 8'hbf) != 0) ||
        (offset == 21 && rx != 0)) begin
                invalid <= 1;
            end
            if (offset >= 42 && offset <= 45) rx_seq <= {rx_seq[23:0], rx};
        end
    end
endmodule
