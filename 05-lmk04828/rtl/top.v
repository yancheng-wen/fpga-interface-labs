module top (
    input  sys_100m,
    output lmk_reset,
    output lmk_sync,
    output lmk_csn,
    output lmk_sclk,
    inout  lmk_sdio
);
    reg [19:0] power = 0;

    always @(posedge sys_100m) if (!power[19]) power <= power + 1'b1;
    assign lmk_reset = !power[19];
    reg [17:0] sync_count = 0;

    always @(posedge sys_100m)
        if (!lmk_reset && sync_count < 20480)
            sync_count <= sync_count + 1'b1;
    assign lmk_sync = (sync_count == 20480);
    wire [ 7:0] addr;
    wire [23:0] cmd;
    wire configured, sdo;
    profile_writer writer (
        sys_100m,
        lmk_reset,
        lmk_csn,
        lmk_sclk,
        sdo,
        configured,
        addr,
        cmd
    );
    assign lmk_sdio = lmk_csn ? 1'bz : sdo;

    monitor mon (
        .clk   (sys_100m),
        .probe0({26'b0, configured, lmk_reset, lmk_sync, lmk_csn, lmk_sclk, sdo, addr, cmd})
    );
endmodule
