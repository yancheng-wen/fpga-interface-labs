`timescale 1ns / 1ps
// Serial words are shifted MSB first. Change SDIO on falling edges.
module serial_write #(
    parameter BITS = 24,
    HALF = 10
) (
    input                 clk,
    input                 rst,
    input                 start,
    input      [BITS-1:0] word,
    output reg            cs,
    output reg            sclk,
    output                sdio,
    output reg            done
);
    reg [BITS-1:0] sh;
    reg [5:0] left;
    integer ticks;
    assign sdio = sh[BITS-1];

    always @(posedge clk) begin
        done <= 0;
        if (rst) begin
            cs    <= 1;
            sclk  <= 0;
            sh    <= 0;
            left  <= 0;
            ticks <= 0;
        end else if (cs) begin
            if (start) begin
                sh    <= word;
                left  <= BITS;
                cs    <= 0;
                ticks <= HALF - 1;
            end
        end else if (ticks > 0) ticks <= ticks - 1;
        else begin
            ticks <= HALF - 1;
            if (left == 0) begin
                cs   <= 1;
                done <= 1;
            end else if (!sclk) sclk <= 1;
            else begin
                sclk <= 0;
                sh   <= sh << 1;
                left <= left - 1;
            end
        end
    end
endmodule
