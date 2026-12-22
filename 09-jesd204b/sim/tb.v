module tb;
    reg clk = 0, valid = 0, reset_n = 0;
    reg [127:0] data;
    wire [63:0] a, b;
    wire strobe;
    unpack dut (
        clk,
        reset_n,
        valid,
        data,
        strobe,
        a,
        b
    );
    always #4 clk = ~clk;
    integer i, j, f;
    reg [63:0] aa, bb;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (3) @(negedge clk);
        reset_n = 1;
        for (i = 0; i < 64; i = i + 1) begin
            valid = (i % 5) != 0;
            for (j = 0; j < 4; j = j + 1) begin
                aa[63-16*j-:16] = 16'h1200 + i * 4 + j;
                bb[63-16*j-:16] = 16'hBCFF - i * 4 - j;
            end
            data = {
                bb[7:0],
                bb[23:16],
                bb[39:32],
                bb[55:48],
                bb[15:8],
                bb[31:24],
                bb[47:40],
                bb[63:56],
                aa[7:0],
                aa[23:16],
                aa[39:32],
                aa[55:48],
                aa[15:8],
                aa[31:24],
                aa[47:40],
                aa[63:56]
            };
            @(negedge clk);
            if (strobe !== valid || (valid && (a !== aa || b !== bb))) $fatal;
            $fdisplay(f, "%d,%d,%d,%d", i, strobe, a[55:48], b[55:48]);
        end
        $display("PASS: dual converter byte order, 64 beats with gaps");
        $finish;
    end
endmodule
