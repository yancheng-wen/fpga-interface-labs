`timescale 1ns / 1ps
module ad9625_transport_unpack #(
    parameter ERROR_LEADS_DATA = 0
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [191:0] rx_tdata,
    input  wire         rx_tvalid,
    input  wire [ 23:0] rx_frame_error,
    output reg  [191:0] sample_data,
    output reg          sample_valid,
    output reg          sample_error
);
    wire [191:0] unpacked_data;
    reg frame_error_d;
    genvar octet;
    generate
        for (octet = 0; octet < 4; octet = octet + 1) begin : g_unpack
            wire [7:0] lane0 = rx_tdata[(0*32)+(octet*8)+:8];
            wire [7:0] lane1 = rx_tdata[(1*32)+(octet*8)+:8];
            wire [7:0] lane2 = rx_tdata[(2*32)+(octet*8)+:8];
            wire [7:0] lane3 = rx_tdata[(3*32)+(octet*8)+:8];
            wire [7:0] lane4 = rx_tdata[(4*32)+(octet*8)+:8];
            wire [7:0] lane5 = rx_tdata[(5*32)+(octet*8)+:8];
            assign unpacked_data[((octet*4+0)*12)+:12] = {lane0, lane1[7:4]};
            assign unpacked_data[((octet*4+1)*12)+:12] = {lane1[3:0], lane2};
            assign unpacked_data[((octet*4+2)*12)+:12] = {lane3, lane4[7:4]};
            assign unpacked_data[((octet*4+3)*12)+:12] = {lane4[3:0], lane5};
        end
    endgenerate
    always @(posedge clk) begin
        if (!rst_n) begin
            sample_data   <= 192'd0;
            sample_valid  <= 1'b0;
            sample_error  <= 1'b0;
            frame_error_d <= 1'b0;
        end else begin
            frame_error_d <= |rx_frame_error;
            sample_valid  <= rx_tvalid;
            if (rx_tvalid) begin
                sample_data  <= unpacked_data;
                sample_error <= ERROR_LEADS_DATA ? frame_error_d : |rx_frame_error;
            end else begin
                sample_error <= 1'b0;
            end
        end
    end
endmodule
