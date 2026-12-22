module axi_test (
    input              clk,
    input              rst,
    input              cal,
    output reg         av,
    output reg         wv,
    output     [511:0] wd,
    output             wl,
    input              ar,
    input              wr,
    input              bv,
    input      [  1:0] br,
    output             bready,
    output             rv,
    input              rr,
    input              dv,
    input      [511:0] rd,
    input              last,
    input      [  1:0] resp,
    output             ready,
    output reg [  2:0] state,
    output reg [  3:0] beat,
    output reg [  7:0] passes,
    output     [ 30:0] addr,
    output     [  7:0] len
);
    localparam WAIT_CAL = 0;
    localparam WRITE = 1;
    localparam RESPONSE = 2;
    localparam READ_ADDR = 3;
    localparam READ_DATA = 4;
    localparam PASS = 5;
    localparam FAIL = 6;
    // Sixteen distinct words per beat. Change the pattern on every pass.
    reg second;
    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : pattern
            localparam [3:0] lane = i;
            assign wd[i*32+:32] = {15'h255a, second, passes, beat, lane};
        end
    endgenerate
    // Split 16 beats at 0x1000. Each beat carries 64 bytes.

    assign addr   = second ? 31'h1000 : 31'h0f00;
    assign len    = second ? 8'd11 : 8'd3;
    assign wl     = beat == len[3:0];
    assign bready = state == RESPONSE;
    assign rv     = state == READ_ADDR;
    assign ready  = state == READ_DATA;

    always @(posedge clk) begin
        if (rst) begin
            state  <= WAIT_CAL;
            av     <= 0;
            wv     <= 0;
            beat   <= 0;
            passes <= 0;
            second <= 0;
        end else
            case (state)
                WAIT_CAL:
                if (cal) begin
                    state <= WRITE;
                    av    <= 1;
                    wv    <= 1;
                end
                WRITE: begin
                    if (ar) av <= 0;
                    if (wv && wr) begin
                        beat <= beat + 1'b1;
                        if (wl) wv <= 0;
                    end
                    if ((!av || ar) && (!wv || (wr && wl))) state <= RESPONSE;
                end
                RESPONSE:
                if (bv) begin
                    beat   <= 0;
                    second <= !second;
                    if (br != 0) state <= FAIL;
                    else state <= second ? READ_ADDR : WAIT_CAL;
                end
                READ_ADDR: if (rr) state <= READ_DATA;
                READ_DATA:
                if (dv) begin
                    if (resp != 0 || last != wl || rd != wd) state <= FAIL;
                    else if (last) begin
                        second <= !second;
                        state  <= second ? PASS : READ_ADDR;
                        if (second) passes <= passes + 1'b1;
                        beat <= 0;
                    end else beat <= beat + 1'b1;
                end
                PASS: state <= WAIT_CAL;
                default: state <= FAIL;
            endcase
    end
endmodule
