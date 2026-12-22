module unpack (
    input              clk,
    input              rst_n,
    input              valid,
    input      [127:0] data,
    output reg         strobe = 0,
    output reg [ 63:0] a = 0,
    b = 0
);
    integer i;
    // Each converter sends four high bytes followed by four low bytes.
    always @(posedge clk) begin
        strobe <= valid && rst_n;
        if (valid && rst_n) begin
            for (i = 0; i < 4; i = i + 1) begin
                a[63-16*i-:16] <= {data[8*i+:8], data[32+8*i+:8]};
                b[63-16*i-:16] <= {data[64+8*i+:8], data[96+8*i+:8]};
            end
        end
    end
endmodule
