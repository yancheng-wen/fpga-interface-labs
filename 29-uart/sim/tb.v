`timescale 1ns/1ps
module tb;
    reg clk = 0, rst_n = 0, send = 0, mode = 1;
    reg [7:0] data;
    wire tx, ready, valid;
    reg corrupt = 0;
    wire rx = tx ^ corrupt;
    wire [7:0] received;
    integer count = 0;
    always #2.5 clk = ~clk;
    uart_tx sender(clk, rst_n, data, send, mode, 3'd4, ready, tx);
    uart_rx receiver(clk, rst_n, rx, 1'b1, mode, 3'd4, received, valid);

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

    // Invert one complete bit cell on the RX line only.
    // Cell 9 is parity, cell 10 is the first stop bit.
    task reject;
        input integer cell_index;
        input odd;
        integer previous;
        begin
            previous = count;
            wait (ready);
            @(negedge clk);
            mode = odd;
            data = 8'h34;
            send = 1;
            @(negedge clk);
            send = 0;
            @(negedge tx);
            repeat (1736 * cell_index) @(negedge clk);
            corrupt = 1;
            repeat (1736) @(negedge clk);
            corrupt = 0;
            repeat (1736 * 4) @(negedge clk);
            if (count != previous) $fatal(1, "Accepted damaged frame");
            $display("DROP cell=%d odd=%b", cell_index, odd);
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
        reject(9, 1);
        reject(9, 0);
        reject(10, 1);
        check(8'h34, 1);
        if (count != 5) $fatal(1, "Recovery failed");
        $display("PASS UART accepted=%d", count);
        $finish;
    end
    initial #1500000 $fatal(1, "Timeout");
endmodule
