module status_tb;
    reg clk = 0;
    reg [1:0] pins = 0;
    wire [1:0] out;
    link_status dut (
        clk,
        pins,
        out
    );
    always #50 clk = ~clk;
    integer n;
    initial begin
        for (n = 1; n <= 4; n = n + 1) begin
            @(negedge clk);
            #13;
            pins = n;
            @(posedge clk);
            #1;
            if (out !== ((n - 1) % 4)) $fatal;
            @(posedge clk);
            #1;
            if (out !== pins) $fatal;
        end
        $display("PASS: both SYNC inputs cross after two clocks");
        $finish;
    end
endmodule
