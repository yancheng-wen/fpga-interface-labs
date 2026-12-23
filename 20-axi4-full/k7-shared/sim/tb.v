`timescale 1ns/1ps
module tb;
    reg clk = 0, rst_n = 0, ready = 0;
    reg [127:0] sample = 0;
    wire [127:0] data;
    wire last, valid, advance;
    integer beat;
    always #5 clk = ~clk;
    always @(posedge clk) if (advance) sample <= sample + 1;
    axi_ddr dut (
        .ui_clk(clk), .rst_n(rst_n), .count_ddr3_PC(32'd0),
        .m_axi_awready(1'b1), .m_axi_wready(ready), .m_axi_bvalid(1'b0),
        .m_axi_wvalid(valid), .m_axi_wlast(last), .m_axi_wdata(data),
        .rden_ddr3(advance), .data_ddr3(sample), .rd_size_ddr3(8'd16),
        .read_ddr(1'b0), .init_calib_complete_0(1'b1)
    );
    initial begin
        repeat (8) @(negedge clk);
        rst_n = 1;
        wait (valid);
        for (beat = 0; beat < 16; beat = beat + 1) begin
            @(negedge clk);
            ready = 0;
            repeat (3) begin
                @(negedge clk);
                if (!valid || data !== beat || last !== (beat == 15))
                    $fatal(1, "Unstable beat %d", beat);
            end
            ready = 1;
        end
        @(negedge clk);
        if (valid) $fatal(1, "Extra beat");
        $display("PASS AXI");
        $finish;
    end
    initial #10000 $fatal(1, "Timeout");
endmodule
