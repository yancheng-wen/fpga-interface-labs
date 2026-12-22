`timescale 1ns / 1ps

module ads127l18_spi #(
    parameter CLK_DIV_VAL = 4'd10,
    parameter REG_TOTAL   = 7'd23
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        init_req,
    input  wire        read_req,
    input  wire [ 6:0] read_addr,
    output reg  [15:0] read_data,
    output reg         done,
    output reg         busy,
    output reg         spi_cs_n,
    output reg         spi_sclk,
    output reg         fpga_tx,
    input  wire        fpga_rx
);

    localparam IDLE=0, INIT_LOAD=1, READ_F1_LOAD=2, READ_F2_LOAD=3,
               SCLK_RISE=4, SCLK_FALL=5, CS_WAIT=6, CS_HIGH_DELAY=7, DONE_PULSE=8;

    reg [3:0] state;
    reg [5:0] clk_cnt;
    reg [3:0] bit_cnt;
    reg [6:0] reg_cnt;
    reg [15:0] tx_bit, rx_bit;
    reg is_read_f1, is_read_f2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            spi_cs_n   <= 1'b1;
            spi_sclk   <= 1'b0;
            fpga_tx    <= 1'b0;
            busy       <= 1'b0;
            done       <= 1'b0;
            reg_cnt    <= 7'd0;
            read_data  <= 16'd0;
            is_read_f1 <= 1'b0;
            is_read_f2 <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    spi_cs_n <= 1'b1;
                    spi_sclk <= 1'b0;
                    fpga_tx  <= 1'b0;
                    if (init_req) begin
                        busy       <= 1'b1;
                        reg_cnt    <= 7'd0;
                        is_read_f1 <= 1'b0;
                        is_read_f2 <= 1'b0;
                        state      <= INIT_LOAD;
                    end else if (read_req) begin
                        busy       <= 1'b1;
                        is_read_f1 <= 1'b1;
                        is_read_f2 <= 1'b0;
                        state      <= READ_F1_LOAD;
                    end
                end

                INIT_LOAD: begin
                    spi_cs_n <= 1'b0;
                    bit_cnt  <= 4'd15;
                    clk_cnt  <= 0;
                    rx_bit   <= 16'd0;

                    case (reg_cnt)
                        7'd0: tx_bit <= 16'h88_07;
                        7'd1: tx_bit <= 16'h89_06;
                        7'd2: tx_bit <= 16'h8B_70;
                        7'd3: tx_bit <= 16'h8D_08;
                        7'd4: tx_bit <= 16'h91_00;
                        7'd5: tx_bit <= 16'h99_00;
                        7'd6: tx_bit <= 16'hA1_00;
                        7'd7: tx_bit <= 16'hA9_00;
                        7'd8: tx_bit <= 16'hB1_00;
                        7'd9: tx_bit <= 16'hB9_00;
                        7'd10: tx_bit <= 16'hC1_00;
                        7'd11: tx_bit <= 16'hC9_00;
                        7'd12: tx_bit <= 16'h92_0D;
                        7'd13: tx_bit <= 16'h9A_0D;
                        7'd14: tx_bit <= 16'hA2_0D;
                        7'd15: tx_bit <= 16'hAA_0D;
                        7'd16: tx_bit <= 16'hB2_0D;
                        7'd17: tx_bit <= 16'hBA_0D;
                        7'd18: tx_bit <= 16'hC2_0D;
                        7'd19: tx_bit <= 16'hCA_0D;
                        7'd20: tx_bit <= 16'h82_60;
                        7'd21: tx_bit <= 16'h8C_60;
                        7'd22: tx_bit <= 16'h8A_00;
                        default: tx_bit <= 16'h00_00;
                    endcase
                    fpga_tx <= 1'b1;
                    state   <= SCLK_RISE;
                end

                READ_F1_LOAD: begin
                    spi_cs_n <= 1'b0;
                    bit_cnt  <= 4'd15;
                    clk_cnt  <= 0;
                    rx_bit   <= 16'd0;
                    tx_bit   <= {1'b0, read_addr, 8'h00};
                    fpga_tx  <= 1'b0;
                    state    <= SCLK_RISE;
                end

                READ_F2_LOAD: begin
                    spi_cs_n <= 1'b0;
                    bit_cnt  <= 4'd15;
                    clk_cnt  <= 0;
                    rx_bit   <= 16'd0;
                    tx_bit   <= 16'h00_00;
                    fpga_tx  <= 1'b0;
                    state    <= SCLK_RISE;
                end

                SCLK_RISE: begin
                    if (clk_cnt == (CLK_DIV_VAL >> 1)) begin
                        spi_sclk <= 1'b1;
                        fpga_tx  <= tx_bit[bit_cnt];
                        clk_cnt  <= clk_cnt + 1'b1;
                    end else if (clk_cnt == CLK_DIV_VAL) begin
                        clk_cnt <= 0;
                        state   <= SCLK_FALL;
                    end else clk_cnt <= clk_cnt + 1'b1;
                end

                SCLK_FALL: begin
                    if (clk_cnt == (CLK_DIV_VAL >> 1)) begin
                        spi_sclk <= 1'b0;
                        rx_bit   <= {rx_bit[14:0], fpga_rx};
                        clk_cnt  <= clk_cnt + 1'b1;
                    end else if (clk_cnt == CLK_DIV_VAL) begin
                        clk_cnt <= 0;
                        if (bit_cnt == 0) begin
                            state <= CS_WAIT;
                        end else begin
                            bit_cnt <= bit_cnt - 1;
                            state   <= SCLK_RISE;
                        end
                    end else clk_cnt <= clk_cnt + 1'b1;
                end

                CS_WAIT: begin
                    if (clk_cnt == CLK_DIV_VAL) begin
                        clk_cnt  <= 0;
                        spi_cs_n <= 1'b1;
                        state    <= CS_HIGH_DELAY;
                    end else clk_cnt <= clk_cnt + 1;
                end

                CS_HIGH_DELAY: begin
                    if (clk_cnt == 6'd40) begin
                        clk_cnt <= 0;
                        if (is_read_f1) begin
                            is_read_f1 <= 1'b0;
                            is_read_f2 <= 1'b1;
                            state      <= READ_F2_LOAD;
                        end else if (is_read_f2) begin
                            is_read_f2 <= 1'b0;
                            read_data  <= rx_bit;
                            state      <= DONE_PULSE;
                        end else begin
                            if (reg_cnt == REG_TOTAL - 1) state <= DONE_PULSE;
                            else begin
                                reg_cnt <= reg_cnt + 1;
                                state   <= INIT_LOAD;
                            end
                        end
                    end else clk_cnt <= clk_cnt + 1;
                end

                DONE_PULSE: begin
                    done  <= 1'b1;
                    busy  <= 1'b0;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
