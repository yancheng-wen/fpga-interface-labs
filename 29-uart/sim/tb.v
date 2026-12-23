`timescale 1ns/1ps
module tb;
    reg clk = 0, rst_n = 0, send = 0, mode = 1;
    reg [7:0] data;
    wire tx, ready, valid;
    wire [7:0] received;
    integer count = 0;
    always #2.5 clk = ~clk;
    uart_tx sender(clk, rst_n, data, send, mode, 3'd4, ready, tx);
    uart_rx receiver(clk, rst_n, tx, 1'b1, mode, 3'd4, received, valid);

    always @(posedge clk) if (valid) begin
        if (received !== data) $fatal(1, "Payload %h expected %h",received,data);
        count = count + 1;
    end

    task check;
        input [7:0] value;
        input odd;
        begin
            wait (ready);
            @(negedge clk);
            data = value;
            mode = odd;
            send = 1;
            @(negedge clk);
            send = 0;
            @(negedge tx);
            repeat (1736 * 9 + 868) @(posedge clk);
            if (tx !== ((^value) ^ odd)) $fatal(1, "Parity mismatch");
            repeat (1736 * 4) @(posedge clk);
        end
    endtask

    initial begin
        repeat (8) @(negedge clk);
        rst_n = 1;
        check(8'h34, 1);
        check(8'h55, 1);
        check(8'h00, 0);
        check(8'h80, 0);
        if (count != 4) $fatal(1, "Missing frame");
        $display("PASS UART");
        $finish;
    end
    initial #1000000 $fatal(1, "Timeout");
endmodule
