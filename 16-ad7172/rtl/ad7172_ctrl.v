module ad7172_ctrl #(
    parameter CLK_FREQ  = 50_000_000,
    parameter SCLK_FREQ = 2_000_000
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        hw_reset_done,
    output reg         spi_start,
    output reg         spi_op_read,
    output reg         spi_skip_cmd,
    output reg  [ 7:0] spi_cmd_byte,
    output reg  [ 5:0] spi_data_bits,
    output reg  [31:0] spi_tx_data,
    input  wire [31:0] spi_rx_data,
    input  wire        spi_busy,
    input  wire        spi_done,
    input  wire        adc_dout_rdy,
    output reg  [23:0] adc_data,
    output reg  [ 3:0] adc_channel,
    output reg         adc_data_valid,
    output reg         adc_error,
    output reg         adc_configured,
    output reg         adc_id_ok,
    output reg         cs_force_low,
    output reg  [ 3:0] fsm_state
);
    localparam        CFG_COUNT       = 8;
    localparam [15:0] CFG_IFMODE      = 16'h0040;
    localparam [15:0] CFG_CH0         = 16'h8001;
    localparam [15:0] CFG_CH1         = 16'h0000;
    localparam [15:0] CFG_CH2         = 16'h0000;
    localparam [15:0] CFG_CH3         = 16'h0000;
    localparam [15:0] CFG_SETUPCON0   = 16'h3C10;
    localparam [15:0] CFG_FILTCON0    = 16'h0014;
    localparam [15:0] CFG_ADCMODE     = 16'h8000;
    localparam        FSM_WAIT_RESET  = 4'd0;
    localparam        FSM_READ_ID     = 4'd1;
    localparam        FSM_WAIT_ID     = 4'd2;
    localparam        FSM_CFG_NEXT    = 4'd3;
    localparam        FSM_CFG_WAIT    = 4'd4;
    localparam        FSM_CFG_DONE    = 4'd5;
    localparam        FSM_MONITOR_RDY = 4'd6;
    localparam        FSM_READ_DATA   = 4'd7;
    localparam        FSM_WAIT_DATA   = 4'd8;
    localparam        FSM_CS_HOLD     = 4'd9;
    localparam        FSM_PRE_READ    = 4'd10;
    localparam [20:0] SETTLE_CYCLES   = 21'd1_500_000;
    reg [ 3:0] state;
    reg [ 3:0] cfg_index;
    reg [20:0] cs_hold_cnt;
    function [5:0] cfg_addr;
        input [3:0] idx;
        case (idx)
            4'd0: cfg_addr = 6'h10;
            4'd1: cfg_addr = 6'h11;
            4'd2: cfg_addr = 6'h12;
            4'd3: cfg_addr = 6'h13;
            4'd4: cfg_addr = 6'h20;
            4'd5: cfg_addr = 6'h28;
            4'd6: cfg_addr = 6'h01;
            4'd7: cfg_addr = 6'h02;
            default: cfg_addr = 6'h00;
        endcase
    endfunction
    function [15:0] cfg_data;
        input [3:0] idx;
        case (idx)
            4'd0: cfg_data = CFG_CH0;
            4'd1: cfg_data = CFG_CH1;
            4'd2: cfg_data = CFG_CH2;
            4'd3: cfg_data = CFG_CH3;
            4'd4: cfg_data = CFG_SETUPCON0;
            4'd5: cfg_data = CFG_FILTCON0;
            4'd6: cfg_data = CFG_ADCMODE;
            4'd7: cfg_data = CFG_IFMODE;
            default: cfg_data = 16'd0;
        endcase
    endfunction
    reg dout_sync1, dout_sync2, dout_d1;
    wire dout_rdy_fall;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dout_sync1 <= 1'b1;
            dout_sync2 <= 1'b1;
            dout_d1    <= 1'b1;
        end else begin
            dout_sync1 <= adc_dout_rdy;
            dout_sync2 <= dout_sync1;
            dout_d1    <= dout_sync2;
        end
    end
    assign dout_rdy_fall = (dout_d1 == 1'b1) && (dout_sync2 == 1'b0);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state          <= FSM_WAIT_RESET;
            cfg_index      <= 4'd0;
            spi_start      <= 1'b0;
            spi_op_read    <= 1'b0;
            spi_skip_cmd   <= 1'b0;
            spi_cmd_byte   <= 8'd0;
            spi_data_bits  <= 6'd0;
            spi_tx_data    <= 32'd0;
            adc_data       <= 24'd0;
            adc_channel    <= 4'd0;
            adc_data_valid <= 1'b0;
            adc_error      <= 1'b0;
            adc_configured <= 1'b0;
            adc_id_ok      <= 1'b0;
            cs_force_low   <= 1'b0;
            fsm_state      <= 4'd0;
            cs_hold_cnt    <= 21'd0;
        end else begin
            spi_start      <= 1'b0;
            adc_data_valid <= 1'b0;
            cs_force_low   <= 1'b0;
            fsm_state      <= state;
            case (state)
                FSM_WAIT_RESET: begin
                    if (hw_reset_done) state <= FSM_READ_ID;
                end
                FSM_READ_ID: begin
                    if (!spi_busy) begin
                        spi_start     <= 1'b1;
                        spi_op_read   <= 1'b1;
                        spi_skip_cmd  <= 1'b0;
                        spi_cmd_byte  <= 8'h47;
                        spi_data_bits <= 6'd16;
                        state         <= FSM_WAIT_ID;
                    end
                end
                FSM_WAIT_ID: begin
                    if (spi_done) begin
                        if (spi_rx_data[15:4] == 12'h00D) begin
                            adc_id_ok <= 1'b1;
                            cfg_index <= 0;
                            state     <= FSM_CFG_NEXT;
                        end else begin
                            adc_id_ok <= 1'b0;
                            state     <= FSM_READ_ID;
                        end
                    end
                end
                FSM_CFG_NEXT: begin
                    if (!spi_busy) begin
                        spi_start     <= 1'b1;
                        spi_op_read   <= 1'b0;
                        spi_skip_cmd  <= 1'b0;
                        spi_cmd_byte  <= {1'b0, 1'b0, cfg_addr(cfg_index)};
                        spi_data_bits <= 6'd16;
                        spi_tx_data   <= {cfg_data(cfg_index), 16'd0};
                        state         <= FSM_CFG_WAIT;
                    end
                end
                FSM_CFG_WAIT: begin
                    if (spi_done) begin
                        if (cfg_index == CFG_COUNT - 1) state <= FSM_CFG_DONE;
                        else begin
                            cfg_index <= cfg_index + 1'b1;
                            state     <= FSM_CFG_NEXT;
                        end
                    end
                end
                FSM_CFG_DONE: begin
                    adc_configured <= 1'b1;
                    cs_hold_cnt    <= SETTLE_CYCLES;
                    state          <= FSM_CS_HOLD;
                end
                FSM_CS_HOLD: begin
                    if (cs_hold_cnt > 0) cs_hold_cnt <= cs_hold_cnt - 1'b1;
                    else state <= FSM_MONITOR_RDY;
                end
                FSM_MONITOR_RDY: begin
                    cs_force_low <= 1'b1;
                    if (!dout_sync2) begin
                        cs_hold_cnt <= 21'd5;
                        state       <= FSM_PRE_READ;
                    end
                end
                FSM_PRE_READ: begin
                    cs_force_low <= 1'b1;
                    if (cs_hold_cnt > 0) cs_hold_cnt <= cs_hold_cnt - 1'b1;
                    else state <= FSM_READ_DATA;
                end
                FSM_READ_DATA: begin
                    cs_force_low <= 1'b1;
                    if (!spi_busy) begin
                        spi_start     <= 1'b1;
                        spi_op_read   <= 1'b1;
                        spi_skip_cmd  <= 1'b0;
                        spi_cmd_byte  <= 8'h44;
                        spi_data_bits <= 6'd32;
                        state         <= FSM_WAIT_DATA;
                    end
                end
                FSM_WAIT_DATA: begin
                    cs_force_low <= 1'b1;
                    if (spi_done) begin
                        adc_channel    <= spi_rx_data[3:0];
                        adc_data       <= spi_rx_data[31:8];
                        adc_data_valid <= 1'b1;
                        adc_error      <= |spi_rx_data[6:4];
                        cs_force_low   <= 1'b1;
                        state          <= FSM_MONITOR_RDY;
                    end
                end
                default: state <= FSM_WAIT_RESET;
            endcase
        end
    end
endmodule
