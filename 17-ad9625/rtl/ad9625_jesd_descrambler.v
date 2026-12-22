`timescale 1ns / 1ps
module ad9625_jesd_descrambler #(
    parameter integer LANES = 8
) (
    input  wire                clk,
    input  wire                rst,
    input  wire                enable,
    input  wire [LANES*32-1:0] data_in,
    output reg  [LANES*32-1:0] data_out
);
    reg [14:0] state[0:LANES-1];
    reg [14:0] next_state[0:LANES-1];
    reg [31:0] serial_in;
    reg [31:0] serial_out;
    reg [46:0] full_state;
    integer lane;
    integer octet;
    always @* begin
        data_out = data_in;
        for (lane = 0; lane < LANES; lane = lane + 1) begin
            for (octet = 0; octet < 4; octet = octet + 1)
            serial_in[31-octet*8-:8] = data_in[lane*32+octet*8+:8];
            full_state       = {state[lane], serial_in};
            serial_out       = full_state[46:15] ^ full_state[45:14] ^ serial_in;
            next_state[lane] = serial_in[14:0];
            for (octet = 0; octet < 4; octet = octet + 1)
            data_out[lane*32+octet*8+:8] = serial_out[31-octet*8-:8];
        end
    end
    always @(posedge clk) begin
        if (rst) begin
            for (lane = 0; lane < LANES; lane = lane + 1) state[lane] <= 15'h7f80;
        end else if (enable) begin
            for (lane = 0; lane < LANES; lane = lane + 1) state[lane] <= next_state[lane];
        end
    end
endmodule
