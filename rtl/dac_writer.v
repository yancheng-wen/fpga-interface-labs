module dac_writer #(
    parameter PERIOD = 100000
) (
    input             clk,
    input             arm,
    output reg        sync_n = 1,
    sclk = 1,
    mosi = 0,
    output reg [23:0] word = 0
);
    reg  [16:0] pause = 0;
    reg  [ 2:0] channel = 0;
    reg  [ 3:0] div = 0;
    reg  [ 4:0] bitno = 0;
    // Command 3 writes and updates one DAC. Eight codes from 0x0100 to 0x0800.
    wire [15:0] code = ({13'b0, channel} + 16'd1) << 8;
    always @(posedge clk) begin
        if (!arm) begin
            sync_n  <= 1;
            sclk    <= 1;
            pause   <= 0;
            channel <= 0;
            div     <= 0;
            mosi    <= 0;
        end else if (sync_n) begin
            if (pause == PERIOD - 1) begin
                word   <= {4'h3, 1'b0, channel, code};
                bitno  <= 23;
                mosi   <= 0;
                sync_n <= 0;
                pause  <= 0;
            end else pause <= pause + 1;
        end else if (div == 9) begin
            div  <= 0;
            sclk <= ~sclk;
            // Hold the last bit through the falling edge.
            if (!sclk) begin
                if (bitno == 0) begin
                    sync_n  <= 1;
                    channel <= channel + 1'b1;
                end else begin
                    bitno <= bitno - 1'b1;
                    mosi  <= word[bitno-1'b1];
                end
            end
        end else div <= div + 1;
    end
endmodule
