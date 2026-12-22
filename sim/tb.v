module tb;
    reg clk = 0, fs = 0;
    reg [7:0] data = 0;
    wire [255:0] frame;
    wire valid;
    frame_rx dut (
        clk,
        fs,
        data,
        frame,
        valid
    );
    always #5 clk = ~clk;
    integer i, j, n, f;
    reg [255:0] expected;
    wire done, busy, cs, sclk, mosi;
    wire [15:0] rd;
    reg rst_n = 0, req = 0;
    integer edges = 0;
    ads127l18_spi spi (
        clk,
        rst_n,
        req,
        1'b0,
        7'b0,
        rd,
        done,
        busy,
        cs,
        sclk,
        mosi,
        1'b0
    );
    always @(posedge sclk) if (!cs) edges = edges + 1;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (3) @(posedge clk);
        for (n = 0; n < 3; n = n + 1) begin
            for (j = 0; j < 8; j = j + 1)
            expected[j*32+:32] = 32'hA0800101 ^ (j * 32'h01010101 + n);
            for (i = 31; i >= 0; i = i - 1) begin
                @(posedge clk);
                fs = i == 31;
                for (j = 0; j < 8; j = j + 1) data[j] = expected[j*32+i];
                @(negedge clk);
                #1;
                $fdisplay(f, "%d,%d,%d,%d", 32 * n + 31 - i, fs, data[0], valid);
                if (valid !== (i == 0)) $fatal;
            end
            if (frame !== expected) $fatal;
        end
        rst_n = 1;
        req   = 1;
        @(negedge clk);
        req = 0;
        wait (done);
        if (edges != 368) $fatal;
        $display("PASS: 3 frames x 8 lanes, 23 SPI words");
        $finish;
    end
    initial #300000 $fatal;
endmodule
