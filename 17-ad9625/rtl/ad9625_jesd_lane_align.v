`timescale 1ns / 1ps
module ad9625_jesd_lane_fifo #(
    parameter integer DEPTH  = 16,
    parameter integer ADDR_W = 4
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        enable,
    input  wire        start,
    input  wire [ 1:0] start_phase,
    input  wire        read_enable,
    input  wire [31:0] data_in,
    input  wire [ 3:0] charisk_in,
    input  wire [ 3:0] error_in,
    output wire [31:0] data_out,
    output wire [ 3:0] charisk_out,
    output wire [ 3:0] error_out,
    output wire        capturing,
    output wire        nonempty,
    output reg         overflow
);
    (* ram_style = "distributed" *) reg [31:0] data_mem[0:DEPTH-1];
    (* ram_style = "distributed" *) reg [3:0] char_mem[0:DEPTH-1];
    (* ram_style = "distributed" *) reg [3:0] err_mem[0:DEPTH-1];
    reg [ADDR_W-1:0] wr_ptr;
    reg [ADDR_W-1:0] rd_ptr;
    reg [ADDR_W:0] count;
    reg capture_reg;
    reg [1:0] byte_phase;
    reg [31:0] previous_data;
    reg [3:0] previous_charisk;
    reg [3:0] previous_error;
    wire [63:0] data_pair = {data_in, previous_data};
    wire [7:0] char_pair = {charisk_in, previous_charisk};
    wire [7:0] error_pair = {error_in, previous_error};
    wire [5:0] data_shift = {byte_phase, 3'b000};
    wire [31:0] aligned_data_in = data_pair >> data_shift;
    wire [3:0] aligned_charisk_in = char_pair >> byte_phase;
    wire [3:0] aligned_error_in = error_pair >> byte_phase;
    wire write_enable = enable && capture_reg;
    assign data_out    = data_mem[rd_ptr];
    assign charisk_out = char_mem[rd_ptr];
    assign error_out   = err_mem[rd_ptr];
    assign capturing   = capture_reg;
    assign nonempty    = (count != 0);
    always @(posedge clk) begin
        if (rst || !enable) begin
            wr_ptr           <= {ADDR_W{1'b0}};
            rd_ptr           <= {ADDR_W{1'b0}};
            count            <= {(ADDR_W + 1) {1'b0}};
            capture_reg      <= 1'b0;
            byte_phase       <= 2'd0;
            previous_data    <= 32'd0;
            previous_charisk <= 4'd0;
            previous_error   <= 4'd0;
            overflow         <= 1'b0;
        end else begin
            overflow <= 1'b0;
            if (start && !capture_reg) begin
                capture_reg      <= 1'b1;
                byte_phase       <= start_phase;
                previous_data    <= data_in;
                previous_charisk <= charisk_in;
                previous_error   <= error_in;
            end else if (capture_reg) begin
                previous_data    <= data_in;
                previous_charisk <= charisk_in;
                previous_error   <= error_in;
            end
            if (write_enable) begin
                if ((count == DEPTH) && !read_enable) begin
                    overflow <= 1'b1;
                end else begin
                    data_mem[wr_ptr] <= aligned_data_in;
                    char_mem[wr_ptr] <= aligned_charisk_in;
                    err_mem[wr_ptr]  <= aligned_error_in;
                    wr_ptr           <= wr_ptr + 1'b1;
                end
            end
            if (read_enable && nonempty) rd_ptr <= rd_ptr + 1'b1;
            case ({
                write_enable && !((count == DEPTH) && !read_enable), read_enable && nonempty
            })
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end
endmodule

module ad9625_jesd_lane_align #(
    parameter integer LANES  = 8,
    parameter integer DEPTH  = 16,
    parameter integer ADDR_W = 4
) (
    input  wire                clk,
    input  wire                rst,
    input  wire                enable,
    input  wire                read_start,
    input  wire [LANES*32-1:0] data_in,
    input  wire [ LANES*4-1:0] charisk_in,
    input  wire [ LANES*4-1:0] error_in,
    output wire [LANES*32-1:0] data_out,
    output wire [ LANES*4-1:0] charisk_out,
    output wire [ LANES*4-1:0] error_out,
    output wire                valid,
    output reg                 locked,
    output wire                overflow
);
    localparam [7:0] K_R = 8'h1c;
    wire [LANES-1:0] r_detect;
    wire [LANES-1:0] capturing;
    wire [LANES-1:0] nonempty;
    wire [LANES-1:0] lane_overflow;
    wire read_enable = read_start && locked && (&nonempty);
    genvar lane;
    generate
        for (lane = 0; lane < LANES; lane = lane + 1) begin : g_lane_fifo
            wire [3:0] r_at_octet;
            wire [1:0] detected_phase;
            assign r_at_octet[0] = charisk_in[lane*4] &&
                                   (data_in[lane*32 +: 8] == K_R) &&
                                   !error_in[lane*4];
            assign r_at_octet[1] = charisk_in[lane*4+1] &&
                                   (data_in[lane*32+8 +: 8] == K_R) &&
                                   !error_in[lane*4+1];
            assign r_at_octet[2] = charisk_in[lane*4+2] &&
                                   (data_in[lane*32+16 +: 8] == K_R) &&
                                   !error_in[lane*4+2];
            assign r_at_octet[3] = charisk_in[lane*4+3] &&
                                   (data_in[lane*32+24 +: 8] == K_R) &&
                                   !error_in[lane*4+3];
            assign r_detect[lane] = |r_at_octet;
            assign detected_phase = r_at_octet[0] ? 2'd0 :
                                    r_at_octet[1] ? 2'd1 :
                                    r_at_octet[2] ? 2'd2 : 2'd3;
            ad9625_jesd_lane_fifo #(
                .DEPTH (DEPTH),
                .ADDR_W(ADDR_W)
            ) fifo_i (
                .clk        (clk),
                .rst        (rst),
                .enable     (enable),
                .start      (r_detect[lane]),
                .start_phase(detected_phase),
                .read_enable(read_enable),
                .data_in    (data_in[lane*32+:32]),
                .charisk_in (charisk_in[lane*4+:4]),
                .error_in   (error_in[lane*4+:4]),
                .data_out   (data_out[lane*32+:32]),
                .charisk_out(charisk_out[lane*4+:4]),
                .error_out  (error_out[lane*4+:4]),
                .capturing  (capturing[lane]),
                .nonempty   (nonempty[lane]),
                .overflow   (lane_overflow[lane])
            );
        end
    endgenerate
    assign valid    = read_enable;
    assign overflow = |lane_overflow;
    always @(posedge clk) begin
        if (rst || !enable) locked <= 1'b0;
        else if (&(capturing | r_detect)) locked <= 1'b1;
    end
endmodule
