module ad7172_spi_master #(
    parameter CLK_FREQ  = 50_000_000,
    parameter SCLK_FREQ = 2_000_000
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,
    output reg         busy,
    output reg         done,
    input  wire        op_read,
    input  wire        skip_cmd,
    input  wire [ 7:0] cmd_byte,
    input  wire [ 5:0] data_bits,
    input  wire [31:0] tx_data,
    output reg  [31:0] rx_data,
    output reg         spi_cs,
    output reg         spi_sclk,
    output reg         spi_mosi,
    input  wire        spi_miso
);
    localparam SCLK_DIV = CLK_FREQ / (2 * SCLK_FREQ);
    localparam DIV_BITS = $clog2(SCLK_DIV);
    reg  [DIV_BITS-1:0] sclk_cnt;
    wire                sclk_toggle;
    reg                 sclk_phase;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_cnt   <= 0;
            sclk_phase <= 0;
        end else if (busy) begin
            if (sclk_cnt == SCLK_DIV - 1) begin
                sclk_cnt   <= 0;
                sclk_phase <= ~sclk_phase;
            end else begin
                sclk_cnt <= sclk_cnt + 1'b1;
            end
        end else begin
            sclk_cnt   <= 0;
            sclk_phase <= 0;
        end
    end
    assign sclk_toggle = busy && (sclk_cnt == SCLK_DIV - 1) && (sclk_phase == 1'b1);
    wire sclk_rising = sclk_toggle;
    wire sclk_falling = busy && (sclk_cnt == SCLK_DIV - 1) && (sclk_phase == 1'b0);
    localparam FSM_IDLE      = 3'd0;
    localparam FSM_SEND_CMD  = 3'd1;
    localparam FSM_XFER_DATA = 3'd2;
    localparam FSM_DONE      = 3'd3;
    reg [2:0] state;
    reg [2:0] state_next;
    reg [6:0] bit_count;
    reg [5:0] data_bit_count;
    reg [7:0] cmd_shift;
    reg [31:0] tx_shift;
    reg [31:0] rx_shift;
    wire do_sample = sclk_rising;
    wire do_drive = sclk_falling;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state          <= FSM_IDLE;
            state_next     <= FSM_IDLE;
            busy           <= 1'b0;
            done           <= 1'b0;
            spi_cs         <= 1'b1;
            spi_sclk       <= 1'b1;
            spi_mosi       <= 1'b0;
            rx_data        <= 32'd0;
            bit_count      <= 7'd0;
            data_bit_count <= 6'd0;
            cmd_shift      <= 8'd0;
            tx_shift       <= 32'd0;
            rx_shift       <= 32'd0;
        end else begin
            done <= 1'b0;
            case (state)
                FSM_IDLE: begin
                    spi_cs   <= 1'b1;
                    spi_sclk <= 1'b1;
                    spi_mosi <= 1'b0;
                    busy     <= 1'b0;
                    if (start) begin
                        busy           <= 1'b1;
                        spi_cs         <= 1'b0;
                        data_bit_count <= data_bits;
                        if (skip_cmd) begin
                            state     <= FSM_XFER_DATA;
                            bit_count <= {1'b0, data_bits};
                            tx_shift  <= tx_data;
                        end else begin
                            state     <= FSM_SEND_CMD;
                            bit_count <= 7'd8;
                            cmd_shift <= cmd_byte;
                            tx_shift  <= tx_data;
                        end
                    end
                end
                FSM_SEND_CMD: begin
                    if (do_drive) begin
                        spi_mosi  <= cmd_shift[7];
                        cmd_shift <= {cmd_shift[6:0], 1'b0};
                    end
                    if (do_sample) begin
                        rx_shift <= {rx_shift[30:0], spi_miso};
                    end
                    if (sclk_toggle) begin
                        if (bit_count == 7'd1) begin
                            if (data_bit_count == 0) begin
                                state <= FSM_DONE;
                            end else begin
                                state     <= FSM_XFER_DATA;
                                bit_count <= {1'b0, data_bit_count};
                            end
                        end else begin
                            bit_count <= bit_count - 1'b1;
                        end
                    end
                    if (sclk_falling) spi_sclk <= 1'b0;
                    if (sclk_rising) spi_sclk <= 1'b1;
                end
                FSM_XFER_DATA: begin
                    if (do_drive && !op_read) begin
                        spi_mosi <= tx_shift[31];
                        tx_shift <= {tx_shift[30:0], 1'b0};
                    end
                    if (do_sample) begin
                        rx_shift <= {rx_shift[30:0], spi_miso};
                    end
                    if (sclk_toggle) begin
                        if (bit_count == 7'd1) begin
                            state <= FSM_DONE;
                        end else begin
                            bit_count <= bit_count - 1'b1;
                        end
                    end
                    if (sclk_falling) spi_sclk <= 1'b0;
                    if (sclk_rising) spi_sclk <= 1'b1;
                end
                FSM_DONE: begin
                    spi_cs   <= 1'b1;
                    spi_sclk <= 1'b1;
                    spi_mosi <= 1'b0;
                    busy     <= 1'b0;
                    done     <= 1'b1;
                    rx_data  <= rx_shift;
                    state    <= FSM_IDLE;
                end
                default: state <= FSM_IDLE;
            endcase
        end
    end
endmodule
