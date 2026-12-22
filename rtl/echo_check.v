`timescale 1ns / 1ps
// Fixed IPv4 / UDP echo from the dedicated test PC. IP ID, TTL and
// checksums depend on the host stack. Require IHL=5, no fragments or VLAN.
module echo_check (
    input             clk,
    input             rst,
    input      [63:0] data,
    input      [ 7:0] keep,
    input             valid,
    input             last,
    input             error,
    output reg [15:0] reply_count,
    output reg [11:0] echo_seq,
    output reg        echo_ok
);
    reg [3:0] beat;
    reg bad;
    reg [11:0] candidate;
    reg hit;

    always @* begin
        case (beat)
            0: hit = data == 64'h0002020000000002;
            1: hit = data[55:0] == 56'h45000801000000;
            2:
                hit = data[15:0] == 16'h3c00 && data[63:56] == 8'h11 && (data[47:32] & 16'hffbf) == 0;
            3: hit = data[63:16] == 48'ha8c0010aa8c0;
            4: hit = data == 64'h280088138913020a;
            5: hit = data[63:48] == 16'h0100;
            6: hit = data == 64'h0908070605040302;
            7: hit = data == 64'h11100f0e0d0c0b0a;
            8: hit = data == 64'h1918171615141312;
            9: hit = data[15:0] == 16'h1b1a;
            default: hit = 0;
        endcase
    end

    always @(posedge clk) begin
        echo_ok <= 0;
        if (rst) begin
            beat        <= 0;
            bad         <= 0;
            reply_count <= 0;
            echo_seq    <= 0;
            candidate   <= 0;
        end else if (valid) begin
            if (beat == 5) candidate <= {data[35:32], data[47:40]};
            if (last) begin
                if (beat == 9 && !bad && hit && !error && keep == 3) begin
                    reply_count <= reply_count + 1'b1;
                    echo_seq    <= candidate;
                    echo_ok     <= 1;
                end
                beat <= 0;
                bad  <= 0;
            end else begin
                bad <= bad || error || !hit || keep != 8'hff;
                if (beat < 10) beat <= beat + 1'b1;
            end
        end
    end
endmodule
