module ad7172_top #(
    parameter CLK_FREQ  = 50_000_000,
    parameter SCLK_FREQ = 2_000_000
) (
    input  wire        clk,
    input  wire        rst_n,
    output wire        adc_cs,
    output wire        adc_sclk,
    output wire        adc_din,
    input  wire        adc_dout,
    output wire [23:0] adc_data,
    output wire [ 3:0] adc_channel,
    output wire        adc_data_valid,
    output wire        adc_error,
    output wire        adc_configured,
    output wire        adc_id_ok,
    output wire [ 3:0] debug_state
);
    localparam RST_SCLK_COUNT = 128;
    localparam RST_DIV        = (CLK_FREQ / (2 * SCLK_FREQ));
    localparam RST_WAIT_MAX   = (CLK_FREQ / 2000);
    localparam RST_DIV_BITS   = $clog2(RST_DIV);
    localparam RST_WAIT_BITS  = $clog2(RST_WAIT_MAX);
    reg                      hw_rst_active;
    reg  [              7:0] hw_rst_bit_cnt;
    reg                      hw_rst_sclk;
    reg  [ RST_DIV_BITS-1:0] hw_rst_div;
    reg  [RST_WAIT_BITS-1:0] hw_rst_wait_cnt;
    reg                      hw_reset_done;
    wire                     in_reset_phase = hw_rst_active && (hw_rst_bit_cnt < RST_SCLK_COUNT);
    wire                     in_wait_phase = hw_rst_active && (hw_rst_bit_cnt >= RST_SCLK_COUNT);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hw_rst_active   <= 1'b1;
            hw_rst_bit_cnt  <= 8'd0;
            hw_rst_sclk     <= 1'b1;
            hw_rst_div      <= 0;
            hw_rst_wait_cnt <= 0;
            hw_reset_done   <= 1'b0;
        end else begin
            if (hw_rst_active) begin
                if (in_reset_phase) begin
                    if (hw_rst_div == RST_DIV - 1) begin
                        hw_rst_div  <= 0;
                        hw_rst_sclk <= ~hw_rst_sclk;
                        if (hw_rst_sclk == 1'b0) begin
                            hw_rst_bit_cnt <= hw_rst_bit_cnt + 1'b1;
                        end
                    end else begin
                        hw_rst_div <= hw_rst_div + 1'b1;
                    end
                end else begin
                    if (hw_rst_wait_cnt >= RST_WAIT_MAX - 1) begin
                        hw_rst_active <= 1'b0;
                        hw_reset_done <= 1'b1;
                    end else begin
                        hw_rst_wait_cnt <= hw_rst_wait_cnt + 1'b1;
                    end
                end
            end
        end
    end
    wire        spi_start;
    wire        spi_op_read;
    wire        spi_skip_cmd;
    wire [ 7:0] spi_cmd_byte;
    wire [ 5:0] spi_data_bits;
    wire [31:0] spi_tx_data;
    wire [31:0] spi_rx_data;
    wire        spi_busy;
    wire        spi_done;
    wire        spi_m_cs;
    wire        spi_m_sclk;
    wire        spi_m_mosi;
    wire        cs_force_low;
    ad7172_spi_master #(
        .CLK_FREQ (CLK_FREQ),
        .SCLK_FREQ(SCLK_FREQ)
    ) u_spi (
        .clk      (clk),
        .rst_n    (rst_n),
        .start    (spi_start),
        .busy     (spi_busy),
        .done     (spi_done),
        .op_read  (spi_op_read),
        .skip_cmd (spi_skip_cmd),
        .cmd_byte (spi_cmd_byte),
        .data_bits(spi_data_bits),
        .tx_data  (spi_tx_data),
        .rx_data  (spi_rx_data),
        .spi_cs   (spi_m_cs),
        .spi_sclk (spi_m_sclk),
        .spi_mosi (spi_m_mosi),
        .spi_miso (adc_dout)
    );
    ad7172_ctrl #(
        .CLK_FREQ (CLK_FREQ),
        .SCLK_FREQ(SCLK_FREQ)
    ) u_ctrl (
        .clk           (clk),
        .rst_n         (rst_n),
        .hw_reset_done (hw_reset_done),
        .spi_start     (spi_start),
        .spi_op_read   (spi_op_read),
        .spi_skip_cmd  (spi_skip_cmd),
        .spi_cmd_byte  (spi_cmd_byte),
        .spi_data_bits (spi_data_bits),
        .spi_tx_data   (spi_tx_data),
        .spi_rx_data   (spi_rx_data),
        .spi_busy      (spi_busy),
        .spi_done      (spi_done),
        .adc_dout_rdy  (adc_dout),
        .adc_data      (adc_data),
        .adc_channel   (adc_channel),
        .adc_data_valid(adc_data_valid),
        .adc_error     (adc_error),
        .adc_configured(adc_configured),
        .adc_id_ok     (adc_id_ok),
        .cs_force_low  (cs_force_low),
        .fsm_state     (debug_state)
    );
    assign adc_cs   = (in_reset_phase) ? 1'b0 : (cs_force_low) ? 1'b0 : spi_m_cs;
    assign adc_sclk = (in_reset_phase) ? hw_rst_sclk : spi_m_sclk;
    assign adc_din  = (in_reset_phase) ? 1'b1 : spi_m_mosi;
endmodule
