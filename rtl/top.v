module top (
    input  clk_100M,
    input  rs485_rx,
    output rs485_tx,
    output rs485_de,
    output rs485_re
);
    wire [7:0] last;
    wire ok, bad;
    assign rs485_re = rs485_de;
    serial_echo port (
        clk_100M,
        rs485_rx,
        rs485_tx,
        rs485_de,
        last,
        ok,
        bad
    );
    monitor ila (
        .clk   (clk_100M),
        .probe0({rs485_rx, rs485_tx, rs485_de, ok, bad, last})
    );
endmodule
