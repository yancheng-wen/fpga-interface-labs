`timescale 1ns / 1ps

// AD9625 3-wire SPI master, MSB first, one register byte per transaction.
// SPI mode follows AD9625 Figure 3: data changes on falling edges and is
// sampled on rising edges.  The 16-bit instruction is R/W, W[1:0]=00,
// A[12:0], followed by one data byte.
module ad9625_spi_master #(
    parameter integer SYS_CLK_HZ  = 100_000_000,
    parameter integer SPI_SCLK_HZ = 100_000
) (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        start,
    input  wire        write_nread,
    input  wire [12:0] address,
    input  wire [7:0]  write_data,
    output reg  [7:0]  read_data,
    output reg         busy,
    output reg         done,

    output reg         spi_csb,
    output reg         spi_sclk,
    output reg         spi_sdio_o,
    output reg         spi_sdio_oe,
    input  wire        spi_sdio_i
);

    // Ceiling division keeps SCLK at or below SPI_SCLK_HZ.  With the default
    // values each half-cycle is 5 us, comfortably above the 10 ns minimum.
    localparam integer HALF_CYCLES_CALC =
        (SYS_CLK_HZ + (2 * SPI_SCLK_HZ) - 1) / (2 * SPI_SCLK_HZ);
    localparam integer HALF_CYCLES = (HALF_CYCLES_CALC < 1) ? 1 : HALF_CYCLES_CALC;
    localparam integer DIV_WIDTH = (HALF_CYCLES <= 2) ? 1 : $clog2(HALF_CYCLES);

    reg [DIV_WIDTH-1:0] divider_count;
    reg [4:0]           bit_index;
    reg [23:0]          tx_frame;
    reg                 transaction_is_write;

    always @(posedge clk) begin
        if (!rst_n) begin
            read_data           <= 8'h00;
            busy                <= 1'b0;
            done                <= 1'b0;
            spi_csb             <= 1'b1;
            spi_sclk            <= 1'b0;
            spi_sdio_o          <= 1'b0;
            spi_sdio_oe         <= 1'b0;
            divider_count       <= {DIV_WIDTH{1'b0}};
            bit_index           <= 5'd0;
            tx_frame            <= 24'h000000;
            transaction_is_write <= 1'b0;
        end else begin
            done <= 1'b0;

            if (!busy) begin
                spi_csb       <= 1'b1;
                spi_sclk      <= 1'b0;
                spi_sdio_oe   <= 1'b0;
                divider_count <= {DIV_WIDTH{1'b0}};

                if (start) begin
                    // R/W is 0 for write and 1 for read. W[1:0]=00 selects
                    // a one-byte transfer in the ADI serial-port protocol.
                    tx_frame             <= {~write_nread, 2'b00, address, write_data};
                    transaction_is_write <= write_nread;
                    read_data            <= 8'h00;
                    bit_index            <= 5'd0;
                    spi_csb              <= 1'b0;
                    spi_sdio_oe          <= 1'b1;
                    spi_sdio_o           <= ~write_nread;
                    busy                 <= 1'b1;
                end
            end else if (divider_count == HALF_CYCLES - 1) begin
                divider_count <= {DIV_WIDTH{1'b0}};

                if (!spi_sclk) begin
                    // Rising edge: AD9625 samples writes; FPGA samples reads.
                    spi_sclk <= 1'b1;
                    if (!transaction_is_write && (bit_index >= 5'd16))
                        read_data <= {read_data[6:0], spi_sdio_i};
                end else begin
                    // Falling edge: prepare the next bit.  For a read, release
                    // SDIO immediately after A0 so the ADC gets a full low
                    // half-cycle to enable its output before D7 is sampled.
                    spi_sclk <= 1'b0;
                    if (bit_index == 5'd23) begin
                        spi_csb     <= 1'b1;
                        spi_sdio_oe <= 1'b0;
                        busy        <= 1'b0;
                        done        <= 1'b1;
                    end else begin
                        bit_index <= bit_index + 1'b1;
                        if (!transaction_is_write && (bit_index >= 5'd15)) begin
                            spi_sdio_oe <= 1'b0;
                        end else begin
                            spi_sdio_oe <= 1'b1;
                            spi_sdio_o  <= tx_frame[22-bit_index];
                        end
                    end
                end
            end else begin
                divider_count <= divider_count + 1'b1;
            end
        end
    end

`ifndef SYNTHESIS
    initial begin
        if (SPI_SCLK_HZ > 25_000_000)
            $error("AD9625 SCLK must not exceed 25 MHz (tCLK >= 40 ns)");
        if ((64'd1000000000 * HALF_CYCLES / SYS_CLK_HZ) < 10)
            $error("AD9625 SCLK high/low time must be at least 10 ns");
    end
`endif

endmodule
