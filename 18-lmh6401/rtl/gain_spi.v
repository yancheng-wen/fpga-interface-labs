module gain_spi (
    input             clk,
    input             enable,
    input      [ 1:0] channel,
    input      [ 5:0] attenuation,
    output reg [ 3:0] cs_n = 15,
    output reg        sclk = 0,
    output            mosi,
    output reg        busy = 0,
    output reg [15:0] word = 0
);
    // Initialize all four devices before accepting a manual update.
    reg [1:0] address = 0, step = 0;
    reg init = 1, previous = 0;
    reg [4:0] divider = 0;
    reg [3:0] bit_index = 15;
    assign mosi = busy && word[bit_index];
    always @(posedge clk) begin
        previous <= enable;
        if (!busy) begin
            if (divider != 0) divider <= divider - 1'b1;
            else if (init || (enable && !previous && attenuation <= 32)) begin
                cs_n <= ~(4'b0001 << (init ? address : channel));
                if (init) begin
                    case (step)
                        0: word <= 16'h0220;
                        1: word <= 16'h0427;
                        default: word <= 16'h0545;
                    endcase
                end else word <= {8'h02, 2'b00, attenuation};
                busy      <= 1;
                bit_index <= 15;
            end
        end else if (divider == 9) begin
            divider <= 0;
            sclk    <= ~sclk;
            if (sclk) begin
                if (bit_index == 0) begin
                    cs_n    <= 15;
                    busy    <= 0;
                    divider <= 20;
                    if (init) begin
                        if (step == 2) begin
                            step    <= 0;
                            address <= address + 1'b1;
                            if (address == 3) init <= 0;
                        end else step <= step + 1'b1;
                    end
                end else bit_index <= bit_index - 1'b1;
            end
        end else divider <= divider + 1'b1;
    end
endmodule
