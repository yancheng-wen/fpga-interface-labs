// Single-peer Ethernet/IPv4 ARP responder. Accept broadcast and unicast queries.
// Check both sender addresses and the requested IP. Ignore target MAC and padding.
module arp_peer (
    input            clk,
    input            start,
    input            take,
    input      [6:0] offset,
    input      [7:0] data,
    input      [6:0] tx_index,
    output reg       match,
    output     [7:0] reply
);
    localparam [335:0] REQUEST = {
        112'hffffffffffff0200000000010806,
        112'h0001080006040001020000000001,
        112'hc0a80a01000000000000c0a80a02
    };
    localparam [335:0] RESPONSE = {
        112'h0200000000010200000000020806,
        112'h0001080006040002020000000002,
        112'hc0a80a02020000000001c0a80a01
    };
    wire [7:0] expected = REQUEST[335-offset*8-:8];
    reg broadcast, directed;

    always @(posedge clk) begin
        if (start) begin
            match     <= 1;
            broadcast <= 1;
            directed  <= 1;
        end else if (take) begin
            if (offset < 6) begin
                if (data != 8'hff) broadcast <= 0;
                if (data != RESPONSE[287-offset*8-:8]) directed <= 0;
            end else if (offset < 42 && (offset < 32 || offset >= 38)) begin
                if (data != expected || !(broadcast || directed)) match <= 0;
            end
        end
    end
    assign reply = tx_index < 42 ? RESPONSE[335-tx_index*8-:8] : 8'h00;
endmodule
