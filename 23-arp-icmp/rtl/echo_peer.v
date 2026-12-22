module echo_peer #(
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


    // One outstanding request. Direct connection, fixed peer and 32 echo bytes.
    reg [7:0] mem[0:73];
    reg [6:0] pos, index;
    reg receiving, sending, is_arp, fault;
    reg [31:0] crc;
    reg [21:0] ip_sum, icmp_sum;
    reg [7:0] high_byte;
    wire start = dv && !receiving && rx == 8'hd5 && !sending;
    wire match;
    wire [7:0] arp_byte;
    wire [6:0] offset = index - 8;
    arp_peer arp (
        clk,
        start,
        receiving && dv,
        pos,
        rx,
        offset,
        match,
        arp_byte
    );
    wire [16:0] ip_fold = ip_sum[15:0] + ip_sum[21:16];
    wire [16:0] ic_fold = icmp_sum[15:0] + icmp_sum[21:16];
    wire [16:0] change = {mem[36], mem[37]} + 17'h00800;
    wire [15:0] echo_sum = change[15:0] + change[16];
    reg  [ 7:0] response;
    wire [ 6:0] size = is_arp ? 60 : 74;
    always @* begin
        response = mem[offset];
        case (offset)
            5, 33: response = 1;
            11, 29: response = 2;
            34: response = 0;
            36: response = echo_sum[15:8];
            37: response = echo_sum[7:0];
            default: response = mem[offset];
        endcase
    end
    wire [7:0] octet = is_arp ? arp_byte : response;
    localparam [287:0] HEADER=288'h02000000000202000000000108004500003c0000000040010000c0a80a01c0a80a020800;
    reg reject;
    always @(posedge clk) begin
        if (rst) begin
            sending    <= 0;
            receiving  <= 0;
            en         <= 0;
            tx         <= 0;
            seq        <= 0;
            returned   <= 0;
            good_count <= 0;
            bad_count  <= 0;
        end else begin
            en <= sending;
            if (start) begin
                receiving <= 1;
                pos       <= 0;
                crc       <= 32'hffffffff;
                fault     <= err;
                reject    <= 0;
                ip_sum    <= 0;
                icmp_sum  <= 0;
            end else if (receiving && dv) begin
                if (pos < 79) pos <= pos + 1;
                if (pos < 74) mem[pos] <= rx;
                if (err) fault <= 1;
                crc <= crc_byte(crc, rx);
                if (pos < 36 && (pos < 18 || pos == 23 || pos >= 26) && rx != HEADER[287-pos*8-:8])
                    reject <= 1;
                if ((pos == 20 && (rx & 8'hbf) != 0) || (pos == 21 && rx != 0)) reject <= 1;
                if (!pos[0]) high_byte <= rx;
                else if (pos >= 14 && pos < 34) ip_sum <= ip_sum + {high_byte, rx};
                else if (pos >= 34 && pos < 74) icmp_sum <= icmp_sum + {high_byte, rx};
            end else if (receiving) begin
                receiving <= 0;
                index     <= 0;
                crc       <= 32'hffffffff;
                if(!fault && !err && crc==32'hdebb20e3 && ((match && pos==64) || (pos==78 && !reject && ip_fold==65535 && ic_fold==65535))) begin
                    is_arp  <= pos == 64;
                    sending <= 1;
                    if (pos == 64) seq <= seq + 1;
                    else good_count <= good_count + 1;
                end else bad_count <= bad_count + 1;
            end else if (sending) begin
                index <= index + 1;
                if (index < 8) tx <= index == 7 ? 8'hd5 : 8'h55;
                else if (offset < size) begin
                    tx  <= octet;
                    crc <= crc_byte(crc, octet);
                end else begin
                    tx  <= ~crc[7:0];
                    crc <= crc >> 8;
                    if (offset == size + 3) begin
                        sending  <= 0;
                        returned <= returned + 1;
                    end
                end
            end
        end
    end
endmodule
