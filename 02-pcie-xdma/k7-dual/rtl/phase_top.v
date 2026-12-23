module phase_top(
    input clk,
    input rst_1,

    input ui_clk,
    input rd_en_ddr,
    output [127:0] rd_data_ddr,
    output [7:0]   rd_size_ddr,

    input pxi_clk,

    input  rd_en_reflection,
    output [31:0] rd_data_reflection,
    output [8:0]  rd_size_reflection,

    output [15:0] DAC1_DA,
    output        DAC1_PD,
    output        DAC1_XOR
);

// ============================
// DDR 假数据
// ============================

assign rd_data_ddr = 128'h12345678_12345678_12345678_12345678;
assign rd_size_ddr = 8'd1;

// ============================
// Reflection 假数据
// ============================

assign rd_data_reflection = 32'hA5A5A5A5;
assign rd_size_reflection = 9'd1;

// ============================
// DAC 输出固定值
// ============================

assign DAC1_DA  = 16'h7FFF;
assign DAC1_PD  = 1'b0;
assign DAC1_XOR = 1'b0;

endmodule
