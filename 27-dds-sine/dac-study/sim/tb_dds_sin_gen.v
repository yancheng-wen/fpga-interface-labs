`timescale 1ns/1ps
module tb_dds_sin_gen;
    reg sys_clk = 0, rst_n = 0;
    wire da1_clk, da1_wrt;
    wire [13:0] da1_data;
    always #5 sys_clk = ~sys_clk;
    dac_top dut(sys_clk, rst_n, da1_clk, da1_wrt, da1_data);
    integer changes = 0;
    reg [13:0] prev;
    initial begin
        #200 rst_n = 1;
        repeat (500) @(posedge da1_clk);
        repeat (256) begin
            @(posedge da1_clk);
            if (^da1_data === 1'bx) $fatal(1, "Unknown sample");
            if (da1_data != prev) changes = changes + 1;
            prev = da1_data;
        end
        if (changes < 200) $fatal(1, "Static output");
        $display("PASS DAC");
        $finish;
    end
    initial #50000 $fatal(1, "Timeout");
endmodule
