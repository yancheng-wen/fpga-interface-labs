`timescale 1ns / 1ps
// 74 bytes before FCS. Byte lane 0 goes on the wire first.
module udp_source #(
    parameter GAP = 156250
) (
    input             clk,
    input             rst,
    input             ready,
    output reg [63:0] data,
    output     [ 7:0] keep,
    output            valid,
    output            last,
    output reg [31:0] seq
);
    reg [ 3:0] beat;
    reg [31:0] wait_count;
    assign valid = !rst && wait_count == 0;
    assign last  = beat == 9;
    assign keep  = last ? 8'h03 : 8'hff;

    always @* begin
        case (beat)
            0: data = 64'h0002010000000002;
            1: data = 64'h0045000802000000;
            2: data = 64'h1140004000003c00;
            3: data = 64'ha8c0020aa8c05da5;
            4: data = 64'h280089138813010a;
            5: data = 64'h0100000000000000;
            6: data = 64'h0908070605040302;
            7: data = 64'h11100f0e0d0c0b0a;
            8: data = 64'h1918171615141312;
            9: data = 64'h0000000000001b1a;
            default: data = 0;
        endcase
        if (beat == 5) data[47:16] = {seq[7:0], seq[15:8], seq[23:16], seq[31:24]};
    end

    always @(posedge clk) begin
        if (rst) begin
            beat       <= 0;
            seq        <= 0;
            wait_count <= GAP;
        end else if (wait_count != 0) wait_count <= wait_count - 1;
        else if (ready) begin
            if (last) begin
                beat       <= 0;
                seq        <= seq + 1;
                wait_count <= GAP;
            end else beat <= beat + 1'b1;
        end
    end
endmodule
