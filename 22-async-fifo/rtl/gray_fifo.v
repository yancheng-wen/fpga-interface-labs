module gray_fifo (
    input             wc,
    input             wrst,
    input             push,
    input      [31:0] din,
    output reg        full,
    input             rc,
    input             rrst,
    input             pop,
    output     [31:0] dout,
    output reg        empty
);
    reg [31:0] ram[0:15];
    reg [4:0] wp, rp, wgray, rgray;
    (* ASYNC_REG="TRUE" *) reg [4:0] rmeta, rsync, wmeta, wsync;
    wire [4:0] wn = wp + (push && !full);
    wire [4:0] rn = rp + (pop && !empty);
    wire [4:0] wg = wn ^ (wn >> 1);
    wire [4:0] rg = rn ^ (rn >> 1);
    // Distributed RAM with asynchronous read. Consume the head only when valid.
    assign dout = ram[rp[3:0]];
    always @(posedge wc) begin
        if (wrst) begin
            wp    <= 0;
            wgray <= 0;
            rmeta <= 0;
            rsync <= 0;
            full  <= 0;
        end else begin
            rmeta <= rgray;
            rsync <= rmeta;
            if (push && !full) ram[wp[3:0]] <= din;
            wp    <= wn;
            wgray <= wg;
            full  <= wg == {~rsync[4:3], rsync[2:0]};
        end
    end
    always @(posedge rc) begin
        if (rrst) begin
            rp    <= 0;
            rgray <= 0;
            wmeta <= 0;
            wsync <= 0;
            empty <= 1;
        end else begin
            wmeta <= wgray;
            wsync <= wmeta;
            rp    <= rn;
            rgray <= rg;
            empty <= rg == wsync;
        end
    end
endmodule
