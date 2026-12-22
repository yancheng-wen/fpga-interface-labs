`timescale 1ns / 1ps
module tb;
    reg clk = 0, rst = 1;
    always #12.5 clk = ~clk;
    reg [27:0] link = 0;
    wire valid;
    wire [23:0] abc;
    wire [11:0] col, line_no;
    pixels uut (
        clk,
        rst,
        link,
        abc,
        valid,
        col,
        line_no
    );
    reg [7:0] a, b, c;
    integer f, i, j, t = 0;

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,fval,lval,dval,valid,col,line_no,a,b,c");
        repeat (2) @(negedge clk);
        rst = 0;
        for (j = 0; j < 2; j = j + 1) begin
            for (i = 0; i < 16; i = i + 1) begin
                a    = i + 16 * j;
                b    = 255 - a;
                c    = 8'h5a ^ a;
                link = {1'b0, c[7:6], b[7:6], a[7:6], 3'b111, c[5:0], b[5:0], a[5:0]};
                @(posedge clk);
                if (!valid || abc !== {c, b, a} || col !== i || line_no !== j) $fatal;
                @(negedge clk);
                if (i == 5) begin
                    link[20] = 0;
                    @(posedge clk);
                    if (valid) $fatal;
                    @(negedge clk);
                end
            end
            link = 28'h0080000;
            repeat (3) @(negedge clk);
        end
        link = 0;
        repeat (2) @(negedge clk);
        if (valid || col !== 0 || line_no !== 0) $fatal;
        $display("PASS: 32 pixel groups, DVAL gaps, line and frame boundaries");
        $fclose(f);
        $finish;
    end

    always @(posedge clk) begin
        t <= t + 1;
        if (!rst)
            $fdisplay(
                f,
                "%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d",
                t,
                link[19],
                link[18],
                link[20],
                valid,
                col,
                line_no,
                abc[7:0],
                abc[15:8],
                abc[23:16]
            );
    end
endmodule
