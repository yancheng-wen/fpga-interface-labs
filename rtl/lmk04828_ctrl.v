`timescale 1ns / 1ps
module lmk04828_ctrl (
    input  wire         sys_clk,
    input  wire         sys_rst,
    input  wire         lmk_config_en,
    output wire         wr_over,
    input  wire         lmk_status_ld,
    output wire [01:00] lmk_clkin_sel,
    output wire         lmk_reset,
    output wire         lmk_sync,
    output wire         lmk_sclk,
    output wire         lmk_csn,
    output wire         lmk_sdo,
    output wire         lmk_sdo_en,
    input  wire         lmk_sdi,
    input  wire         pxi_fpga_start
);
    reg  [01:00] r_lmk_config_en;
    wire         cmd_ready;
    reg          cmd_en;
    reg  [01:00] cmd_data;
    wire [12:00] rd_addr;
    wire         status_en;
    wire [07:00] status_reg;
    wire [07:00] wr_data;
    spi_lmk04828 u_spi_lmk04828 (
        .sys_clk       (sys_clk),
        .sys_rst       (sys_rst),
        .cmd_ready     (cmd_ready),
        .cmd_en        (cmd_en),
        .cmd_data      (cmd_data),
        .rd_addr       (rd_addr),
        .wr_data       (wr_data),
        .wr_over       (wr_over),
        .status_en     (status_en),
        .status_reg    (status_reg),
        .lmk_status_ld (lmk_status_ld),
        .lmk_clkin_sel (lmk_clkin_sel),
        .lmk_reset     (lmk_reset),
        .lmk_sync      (lmk_sync),
        .lmk_sclk      (lmk_sclk),
        .lmk_csn       (lmk_csn),
        .lmk_sdo       (lmk_sdo),
        .lmk_sdo_en    (lmk_sdo_en),
        .lmk_sdi       (lmk_sdi),
        .pxi_fpga_start(pxi_fpga_start)
    );
    wire [15:00] vio_out;
    wire [08:00] vio_in;
    assign vio_in  = {status_en, status_reg};
    assign vio_out = 0;
    assign wr_data = 0;
    assign rd_addr = vio_out[12:00];
    always @(posedge sys_clk) begin
        if (sys_rst) r_lmk_config_en <= 2'd0;
        else r_lmk_config_en <= {r_lmk_config_en[0], lmk_config_en};
    end
    reg vio_out_15_d1 = 0;
    always @(posedge sys_clk) begin
        vio_out_15_d1 <= vio_out[15];
    end
    always @(posedge sys_clk) begin
        if (sys_rst) begin
            cmd_en   <= 1'b0;
            cmd_data <= 2'd0;
        end else begin
            if (r_lmk_config_en == 2'b01) begin
                cmd_en   <= 1'b1;
                cmd_data <= 2'd1;
            end else if ((~vio_out_15_d1) && vio_out[15]) begin
                cmd_en   <= 1'b1;
                cmd_data <= vio_out[14:13];
            end else begin
                cmd_en <= 1'b0;
            end
        end
    end
endmodule
