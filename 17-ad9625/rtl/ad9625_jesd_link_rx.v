`timescale 1ns / 1ps
module ad9625_jesd_link_rx #(
    parameter integer LANES  = 6,
    parameter integer NPRIME = 12
) (
    input  wire                clk,
    input  wire                rst,
    input  wire                phy_ready,
    input  wire                sysref,
    input  wire                pair_align_ready,
    input  wire [LANES*32-1:0] phy_data,
    input  wire [ LANES*4-1:0] phy_charisk,
    input  wire [ LANES*4-1:0] phy_disperr,
    input  wire [ LANES*4-1:0] phy_notintable,
    output reg                 sync_n,
    output reg                 comma_align,
    output wire [LANES*32-1:0] rx_tdata,
    output wire                rx_tvalid,
    output wire [ LANES*4-1:0] rx_frame_error,
    output wire                link_up,
    output wire [         2:0] debug_state,
    output wire                debug_sysref_seen,
    output wire                debug_align_locked,
    output wire                debug_align_overflow,
    output wire                debug_ilas_bad,
    output wire                debug_aligned_valid,
    output wire [         5:0] debug_data_error_count,
    output wire [LANES*32-1:0] debug_aligned_data,
    output wire [         4:0] debug_ilas_word_count,
    output wire [        15:0] debug_ilas_error_reason,
    output wire [ LANES*3-1:0] debug_lane_lid_map
);
    localparam [2:0] ST_CGS    = 3'd0;
    localparam [2:0] ST_WAIT_R = 3'd1;
    localparam [2:0] ST_ILAS   = 3'd2;
    localparam [2:0] ST_DATA   = 3'd3;
    localparam [7:0] K_K = 8'hbc;
    localparam [7:0] K_R = 8'h1c;
    localparam [7:0] K_A = 8'h7c;
    localparam [7:0] K_Q = 8'h9c;
    localparam [7:0] K_F = 8'hfc;
    (* max_fanout = 8 *) reg rst_local = 1'b1;
    always @(posedge clk) rst_local <= rst;
    wire [LANES*4-1:0] phy_error = phy_disperr | phy_notintable;
    reg [2:0] state;
    reg [3:0] cgs_count;
    reg [15:0] wait_count;
    reg [4:0] ilas_word_count;
    reg ilas_bad;
    reg [15:0] ilas_error_reason_latched;
    reg [5:0] data_error_count;
    reg link_scrambling;
    reg [2:0] lane_lid[0:LANES-1];
    (* ASYNC_REG = "TRUE" *) reg sysref_meta;
    (* ASYNC_REG = "TRUE" *) reg sysref_sync;
    reg sysref_d;
    reg sysref_seen;
    always @(posedge clk) begin
        if (rst) begin
            sysref_meta <= 1'b0;
            sysref_sync <= 1'b0;
            sysref_d    <= 1'b0;
            sysref_seen <= 1'b0;
        end else begin
            sysref_meta <= sysref;
            sysref_sync <= sysref_meta;
            sysref_d    <= sysref_sync;
            if (sysref_sync && !sysref_d) sysref_seen <= 1'b1;
        end
    end
    reg all_lanes_k;
    integer lane;
    integer octet;
    reg lane_has_k;
    always @* begin
        all_lanes_k = phy_ready;
        for (lane = 0; lane < LANES; lane = lane + 1) begin
            lane_has_k = 1'b0;
            for (octet = 0; octet < 4; octet = octet + 1)
            if (phy_charisk[lane*4+octet] &&
                    (phy_data[lane*32+octet*8 +: 8] == K_K) &&
                    !phy_error[lane*4+octet])
                lane_has_k = 1'b1;
            if (!lane_has_k) all_lanes_k = 1'b0;
        end
    end
    wire [LANES*32-1:0] aligned_data;
    wire [LANES*4-1:0] aligned_charisk;
    wire [LANES*4-1:0] aligned_error;
    wire aligned_valid;
    wire align_locked;
    wire align_overflow;
    ad9625_jesd_lane_align #(
        .LANES (LANES),
        .DEPTH (32),
        .ADDR_W(5)
    ) lane_align_i (
        .clk        (clk),
        .rst        (rst_local || state == ST_CGS),
        .enable     (state == ST_WAIT_R || state == ST_ILAS || state == ST_DATA),
        .read_start (state == ST_ILAS || state == ST_DATA),
        .data_in    (phy_data),
        .charisk_in (phy_charisk),
        .error_in   (phy_error),
        .data_out   (aligned_data),
        .charisk_out(aligned_charisk),
        .error_out  (aligned_error),
        .valid      (aligned_valid),
        .locked     (align_locked),
        .overflow   (align_overflow)
    );
    reg ilas_word_error;
    reg [15:0] ilas_error_reason;
    reg [2:0] mf_index;
    reg [2:0] word_in_mf;
    always @* begin
        mf_index          = ilas_word_count[4:3];
        word_in_mf        = ilas_word_count[2:0];
        ilas_word_error   = |aligned_error;
        ilas_error_reason = 16'd0;
        if (|aligned_error) ilas_error_reason[0] = 1'b1;
        for (lane = 0; lane < LANES; lane = lane + 1) begin
            if (word_in_mf == 0 &&
                !(aligned_charisk[lane*4] &&
                  aligned_data[lane*32 +: 8] == K_R)) begin
                ilas_word_error      = 1'b1;
                ilas_error_reason[1] = 1'b1;
            end
            if (word_in_mf == 7 &&
                !(aligned_charisk[lane*4+3] &&
                  aligned_data[lane*32+24 +: 8] == K_A)) begin
                ilas_word_error      = 1'b1;
                ilas_error_reason[2] = 1'b1;
            end
            if (mf_index == 1 && word_in_mf == 0) begin
                if (!(aligned_charisk[lane*4+1] && aligned_data[lane*32+8+:8] == K_Q)) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[3] = 1'b1;
                end
            end
            if (mf_index == 1 && word_in_mf == 1) begin
                if (aligned_data[lane*32+:8] >= LANES) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[4] = 1'b1;
                end
                if (aligned_data[lane*32+8+:5] != LANES - 1) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[5] = 1'b1;
                end
                if ((aligned_data[lane*32+13 +: 2] != 0) ||
                    (aligned_data[lane*32+15] != aligned_data[15]) ||
                    (aligned_data[lane*32+16 +: 8] != 0)) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[6] = 1'b1;
                end
                if (aligned_data[lane*32+24+:5] != 5'd31) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[7] = 1'b1;
                end
            end
            if (mf_index == 1 && word_in_mf == 2) begin
                if (aligned_data[lane*32+:8] != 8'd0) begin
                    ilas_word_error      = 1'b1;
                    ilas_error_reason[9] = 1'b1;
                end
                if (aligned_data[lane*32+8+:5] != 5'd11) begin
                    ilas_word_error       = 1'b1;
                    ilas_error_reason[10] = 1'b1;
                end
                if (aligned_data[lane*32+16+:5] != NPRIME - 1) begin
                    ilas_word_error       = 1'b1;
                    ilas_error_reason[11] = 1'b1;
                end
                if (aligned_data[lane*32+21+:3] != 3'b001) begin
                    ilas_word_error       = 1'b1;
                    ilas_error_reason[12] = 1'b1;
                end
                if (aligned_data[lane*32+24+:5] != 5'd3) begin
                    ilas_word_error       = 1'b1;
                    ilas_error_reason[13] = 1'b1;
                end
            end
        end
        if (mf_index == 1 && word_in_mf == 1) begin
            for (lane = 0; lane < LANES; lane = lane + 1)
            for (octet = lane + 1; octet < LANES; octet = octet + 1)
            if (aligned_data[lane*32+:3] == aligned_data[octet*32+:3]) begin
                ilas_word_error      = 1'b1;
                ilas_error_reason[8] = 1'b1;
            end
        end
    end
    reg [7:0] last_octet[0:LANES-1];
    reg [7:0] last_octet_next[0:LANES-1];
    reg [LANES*32-1:0] replaced_data;
    reg [LANES*4-1:0] data_word_error;
    reg [7:0] octet_value;
    always @* begin
        replaced_data   = aligned_data;
        data_word_error = aligned_error;
        for (lane = 0; lane < LANES; lane = lane + 1) begin
            last_octet_next[lane] = last_octet[lane];
            for (octet = 0; octet < 4; octet = octet + 1) begin
                octet_value = aligned_data[lane*32+octet*8+:8];
                if (aligned_charisk[lane*4+octet]) begin
                    if (octet_value == K_F || octet_value == K_A)
                        replaced_data[lane*32+octet*8+:8] = last_octet_next[lane];
                    else begin
                        replaced_data[lane*32+octet*8+:8] = 8'h00;
                        data_word_error[lane*4+octet]     = 1'b1;
                    end
                end else begin
                    last_octet_next[lane] = octet_value;
                end
            end
        end
    end
    wire [LANES*32-1:0] descrambled_data;
    ad9625_jesd_descrambler #(
        .LANES(LANES)
    ) descrambler_i (
        .clk     (clk),
        .rst     (rst_local || state != ST_DATA),
        .enable  (state == ST_DATA && aligned_valid),
        .data_in (replaced_data),
        .data_out(descrambled_data)
    );
    wire [LANES*32-1:0] payload_data = link_scrambling ? descrambled_data : replaced_data;
    reg [LANES*32-1:0] logical_data;
    reg [LANES*4-1:0] logical_error;
    integer map_lane;
    always @* begin
        logical_data  = 0;
        logical_error = 0;
        for (map_lane = 0; map_lane < LANES; map_lane = map_lane + 1) begin
            logical_data[lane_lid[map_lane]*32+:32] = payload_data[map_lane*32+:32];
            logical_error[lane_lid[map_lane]*4+:4]  = data_word_error[map_lane*4+:4];
        end
    end
    assign rx_tdata                = logical_data;
    assign rx_tvalid               = (state == ST_DATA) && aligned_valid;
    assign rx_frame_error          = logical_error;
    assign link_up                 = (state == ST_DATA) && phy_ready && align_locked;
    assign debug_state             = state;
    assign debug_sysref_seen       = sysref_seen;
    assign debug_align_locked      = align_locked;
    assign debug_align_overflow    = align_overflow;
    assign debug_ilas_bad          = ilas_bad;
    assign debug_aligned_valid     = aligned_valid;
    assign debug_data_error_count  = data_error_count;
    assign debug_aligned_data      = aligned_data;
    assign debug_ilas_word_count   = ilas_word_count;
    assign debug_ilas_error_reason = ilas_error_reason_latched;
    genvar lid;
    generate
        for (lid = 0; lid < LANES; lid = lid + 1) begin : g_lid
            assign debug_lane_lid_map[lid*3+:3] = lane_lid[lid];
        end
    endgenerate
    always @(posedge clk) begin
        if (rst_local || !phy_ready) begin
            state                     <= ST_CGS;
            sync_n                    <= 1'b0;
            comma_align               <= 1'b1;
            cgs_count                 <= 4'd0;
            wait_count                <= 16'd0;
            ilas_word_count           <= 5'd0;
            ilas_bad                  <= 1'b0;
            ilas_error_reason_latched <= 16'd0;
            data_error_count          <= 6'd0;
            link_scrambling           <= 1'b0;
            for (lane = 0; lane < LANES; lane = lane + 1) begin
                last_octet[lane] <= 8'h00;
                lane_lid[lane]   <= lane[2:0];
            end
        end else begin
            case (state)
                ST_CGS: begin
                    sync_n      <= 1'b0;
                    comma_align <= 1'b1;
                    if (all_lanes_k && sysref_seen) begin
                        if (cgs_count == 4'd7) begin
                            state      <= ST_WAIT_R;
                            sync_n     <= 1'b1;
                            cgs_count  <= 4'd0;
                            wait_count <= 16'd0;
                        end else begin
                            cgs_count <= cgs_count + 1'b1;
                        end
                    end else begin
                        cgs_count <= 4'd0;
                    end
                end
                ST_WAIT_R: begin
                    sync_n      <= 1'b1;
                    comma_align <= 1'b1;
                    wait_count  <= wait_count + 1'b1;
                    if (align_overflow || wait_count == 16'hffff) begin
                        state <= ST_CGS;
                    end else if (align_locked && pair_align_ready) begin
                        state                     <= ST_ILAS;
                        comma_align               <= 1'b0;
                        ilas_word_count           <= 5'd0;
                        ilas_bad                  <= 1'b0;
                        ilas_error_reason_latched <= 16'd0;
                    end
                end
                ST_ILAS: begin
                    sync_n      <= 1'b1;
                    comma_align <= 1'b0;
                    if (aligned_valid) begin
                        ilas_bad                  <= ilas_bad | ilas_word_error;
                        ilas_error_reason_latched <= ilas_error_reason_latched | ilas_error_reason;
                        if (mf_index == 1 && word_in_mf == 1)
                            for (lane = 0; lane < LANES; lane = lane + 1) begin
                                lane_lid[lane] <= aligned_data[lane*32+:3];
                                if (lane == 0) link_scrambling <= aligned_data[15];
                            end
                        if (ilas_word_count == 5'd31) begin
                            if (ilas_bad || ilas_word_error) begin
                                state  <= ST_CGS;
                                sync_n <= 1'b0;
                            end else begin
                                state            <= ST_DATA;
                                data_error_count <= 6'd0;
                                for (lane = 0; lane < LANES; lane = lane + 1)
                                last_octet[lane] <= 8'h00;
                            end
                        end else begin
                            ilas_word_count <= ilas_word_count + 1'b1;
                        end
                    end
                end
                ST_DATA: begin
                    sync_n      <= 1'b1;
                    comma_align <= 1'b0;
                    if (aligned_valid) begin
                        for (lane = 0; lane < LANES; lane = lane + 1)
                        last_octet[lane] <= last_octet_next[lane];
                        if (|data_word_error) begin
                            if (data_error_count == 6'd31) begin
                                state  <= ST_CGS;
                                sync_n <= 1'b0;
                            end else begin
                                data_error_count <= data_error_count + 1'b1;
                            end
                        end else begin
                            data_error_count <= 6'd0;
                        end
                    end
                end
                default: state <= ST_CGS;
            endcase
        end
    end
endmodule
