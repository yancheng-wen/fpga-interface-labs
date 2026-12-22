`timescale 1ns / 1ps
module tb;
    reg clk = 1'b0;
    reg rst = 1'b1;
    reg phy_ready = 1'b0;
    reg sysref = 1'b0;
    reg [191:0] phy_data = 192'd0;
    reg [23:0] phy_charisk = 24'd0;
    reg [23:0] phy_disperr = 32'd0;
    reg [23:0] phy_notintable = 32'd0;
    wire sync_n;
    wire comma_align;
    wire [191:0] rx_tdata;
    wire rx_tvalid;
    wire [23:0] rx_frame_error;
    wire link_up;
    integer cycle;
    integer lane;
    integer local_cycle;
    integer valid_count;
    reg [31:0] lane_word;
    reg [3:0] lane_charisk;
    reg [2:0] state_d = 3'h7;
    always #3.2 clk = ~clk;
    always @(posedge clk) begin
        if (dut.state != state_d) begin
            $display("INFO t=%0t state=%0d align=%b ilas_count=%0d ilas_bad=%b", $time, dut.state,
                     dut.align_locked, dut.ilas_word_count, dut.ilas_bad);
            state_d <= dut.state;
        end
        if (dut.state == 2 && dut.aligned_valid && dut.ilas_word_error)
            $display(
                "ILAS_ERR t=%0t count=%0d data0=%h char0=%h",
                $time,
                dut.ilas_word_count,
                dut.aligned_data[31:0],
                dut.aligned_charisk[3:0]
            );
    end
    ad9625_jesd_link_rx dut (
        .clk             (clk),
        .rst             (rst),
        .phy_ready       (phy_ready),
        .sysref          (sysref),
        .pair_align_ready(dut.align_locked),
        .phy_data        (phy_data),
        .phy_charisk     (phy_charisk),
        .phy_disperr     (phy_disperr),
        .phy_notintable  (phy_notintable),
        .sync_n          (sync_n),
        .comma_align     (comma_align),
        .rx_tdata        (rx_tdata),
        .rx_tvalid       (rx_tvalid),
        .rx_frame_error  (rx_frame_error),
        .link_up         (link_up)
    );
    task set_k_word;
        integer k;
        begin
            for (k = 0; k < 6; k = k + 1) begin
                phy_data[k*32+:32]  = 32'hbcbcbcbc;
                phy_charisk[k*4+:4] = 4'hf;
            end
        end
    endtask
    task make_ilas_word;
        input integer lane_id;
        input integer word_number;
        output [31:0] data_value;
        output [3:0] char_value;
        integer mf;
        integer wi;
        begin
            mf         = word_number / 8;
            wi         = word_number % 8;
            data_value = 32'h55443322;
            char_value = 4'h0;
            if (wi == 0) begin
                data_value[7:0] = 8'h1c;
                char_value[0]   = 1'b1;
            end
            if (wi == 7) begin
                data_value[31:24] = 8'h7c;
                char_value[3]     = 1'b1;
            end
            if (mf == 1 && wi == 0) begin
                data_value[15:8]  = 8'h9c;
                data_value[23:16] = 8'h00;
                data_value[31:24] = 8'h00;
                char_value[1]     = 1'b1;
            end
            if (mf == 1 && wi == 1) data_value = {8'h1f, 8'h00, 8'h05, lane_id[7:0]};
            if (mf == 1 && wi == 2) data_value = {8'h03, 8'h2b, 8'h0b, 8'h00};
        end
    endtask
    task make_phase_shifted_word;
        input integer lane_id;
        input integer aligned_cycle;
        input integer byte_phase;
        output [31:0] data_value;
        output [3:0] char_value;
        integer raw_octet;
        integer byte_index;
        integer source_word;
        integer source_octet;
        reg [31:0] source_data;
        reg [3:0] source_char;
        begin
            data_value = 32'd0;
            char_value = 4'd0;
            for (raw_octet = 0; raw_octet < 4; raw_octet = raw_octet + 1) begin
                byte_index = aligned_cycle * 4 + raw_octet - byte_phase;
                if (byte_index < 0) begin
                    data_value[raw_octet*8+:8] = 8'hbc;
                    char_value[raw_octet]      = 1'b1;
                end else if (byte_index < 128) begin
                    source_word  = byte_index / 4;
                    source_octet = byte_index % 4;
                    make_ilas_word(lane_id, source_word, source_data, source_char);
                    data_value[raw_octet*8+:8] = source_data[source_octet*8+:8];
                    char_value[raw_octet]      = source_char[source_octet];
                end else begin
                    data_value[raw_octet*8+:8] = byte_index[7:0] + lane_id[7:0];
                    char_value[raw_octet]      = 1'b0;
                end
            end
        end
    endtask
    initial begin
        repeat (6) @(posedge clk);
        rst       <= 1'b0;
        phy_ready <= 1'b1;
        @(negedge clk);
        sysref = 1'b1;
        @(negedge clk);
        sysref = 1'b0;
        set_k_word();
        repeat (12) @(posedge clk);
        if (!sync_n) begin
            $display("FAIL: receiver did not release SYNC after CGS");
            $fatal;
        end
        for (cycle = 0; cycle < 42; cycle = cycle + 1) begin
            @(negedge clk);
            phy_charisk = 24'd0;
            for (lane = 0; lane < 6; lane = lane + 1) begin
                local_cycle = cycle - (lane % 4);
                if (local_cycle < 0) begin
                    phy_data[lane*32+:32]  = 32'hbcbcbcbc;
                    phy_charisk[lane*4+:4] = 4'hf;
                end else begin
                    make_phase_shifted_word(lane ^ 1, local_cycle, (lane + 1) % 4, lane_word,
                                            lane_charisk);
                    phy_data[lane*32+:32]  = lane_word;
                    phy_charisk[lane*4+:4] = lane_charisk;
                end
            end
        end
        @(negedge clk);
        phy_charisk = 24'd0;
        for (lane = 0; lane < 6; lane = lane + 1) phy_data[lane*32+:32] = 32'h89abcdef + lane;
        valid_count = 0;
        repeat (20) begin
            @(posedge clk);
            if (rx_tvalid) valid_count = valid_count + 1;
        end
        if (!link_up || valid_count == 0) begin
            $display("FAIL: link did not enter DATA, link_up=%b valid_count=%0d", link_up,
                     valid_count);
            $fatal;
        end
        if (dut.link_scrambling !== 1'b0) begin
            $display("FAIL: DUT did not learn SCR=0 from ILAS");
            $fatal;
        end
        for (lane = 0; lane < 6; lane = lane + 1) begin
            if (dut.lane_lid[lane] != (lane ^ 1)) begin
                $display("FAIL: physical lane %0d learned LID %0d, expected %0d", lane,
                         dut.lane_lid[lane], (lane ^ 1));
                $fatal;
            end
            if (rx_tdata[lane*32+:32] !== dut.replaced_data[(lane^1)*32+:32]) begin
                $display("FAIL: SCR=0 bypass/remap lane %0d data=%h expected=%h", lane,
                         rx_tdata[lane*32+:32], dut.replaced_data[(lane^1)*32+:32]);
                $fatal;
            end
        end
        if (|rx_frame_error) begin
            $display("FAIL: unexpected data error %h", rx_frame_error);
            $fatal;
        end
        $display("PASS: CGS, byte-phase/word-skew ILAS and DATA transition completed");
        $finish;
    end
    integer f, t = 0;
    initial f = $fopen("trace.csv", "w");
    always @(posedge clk) begin
        $fdisplay(f, "%d,%d,%d,%d", t, sync_n, link_up, rx_tvalid);
        t = t + 1;
    end
endmodule
