`timescale 1ns / 1ps
module window_ram (
    input              clk,
    input              rstn,
    input      [  3:0] awid,
    input      [ 63:0] awaddr,
    input      [  7:0] awlen,
    input      [  2:0] awsize,
    input      [  1:0] awburst,
    input              awvalid,
    output             awready,
    input      [127:0] wdata,
    input      [ 15:0] wstrb,
    input              wvalid,
    input              wlast,
    output             wready,
    output reg [  3:0] bid,
    output reg [  1:0] bresp,
    output reg         bvalid,
    input              bready,
    input      [  3:0] arid,
    input      [ 63:0] araddr,
    input      [  7:0] arlen,
    input      [  2:0] arsize,
    input      [  1:0] arburst,
    input              arvalid,
    output             arready,
    output reg [127:0] rdata,
    output reg         rvalid,
    output             rlast,
    output reg [  3:0] rid,
    output reg [  1:0] rresp,
    input              rready
);
    // One burst in flight. Only aligned full-width INCR inside the 4 KiB window.
    localparam IDLE = 0, WRITE = 1, RESP = 2, READ = 3;
    reg [1:0] state;
    reg [7:0] index, left;
    reg [127:0] mem[0:255];
    integer j;

    function bad;
        input [63:0] addr;
        input [7:0] len;
        input [2:0] size;
        input [1:0] burst;
        begin
            bad = |addr[63:12] || |addr[3:0] || size != 4 || burst != 1 ||
                  ({1'b0, addr[11:4]} + {1'b0, len} > 9'd255);
        end
    endfunction
    assign awready = rstn && state == IDLE;
    assign arready = awready && !awvalid;
    assign wready  = state == WRITE;
    assign rlast   = left == 0;

    always @(posedge clk) begin
        if (!rstn) begin
            state  <= IDLE;
            bvalid <= 0;
            rvalid <= 0;
        end else
            case (state)
                IDLE:
                if (awvalid) begin
                    state <= WRITE;
                    index <= awaddr[11:4];
                    left  <= awlen;
                    bid   <= awid;
                    bresp <= bad(awaddr, awlen, awsize, awburst) ? 2'b10 : 0;
                end else if (arvalid) begin
                    state <= READ;
                    index <= araddr[11:4];
                    left  <= arlen;
                    rid   <= arid;
                    rresp <= bad(araddr, arlen, arsize, arburst) ? 2'b10 : 0;
                end
                WRITE:
                if (wvalid) begin
                    index <= index + 1'b1;
                    left  <= left - 1'b1;
                    if (wlast != (left == 0)) bresp <= 2'b10;
                    if (left == 0 || wlast) begin
                        state  <= RESP;
                        bvalid <= 1;
                    end
                end
                RESP:
                if (bready) begin
                    bvalid <= 0;
                    state  <= IDLE;
                end
                READ:
                if (!rvalid) rvalid <= 1;
                else if (rready) begin
                    rvalid <= 0;
                    index  <= index + 1'b1;
                    left   <= left - 1'b1;
                    if (rlast) state <= IDLE;
                end
            endcase
    end

    always @(posedge clk) begin
        if (rstn && wready && wvalid && bresp == 0)
            for (j = 0; j < 16; j = j + 1) if (wstrb[j]) mem[index][8*j+:8] <= wdata[8*j+:8];
        if (state == READ && !rvalid) rdata <= rresp == 0 ? mem[index] : 128'b0;
    end
endmodule
