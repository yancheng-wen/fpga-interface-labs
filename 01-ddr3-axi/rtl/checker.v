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
    output reg [  7:0] passes
);
    localparam WAIT_CAL = 0;
    localparam WRITE = 1;
    localparam RESPONSE = 2;
    localparam READ_ADDR = 3;
    localparam READ_DATA = 4;
    localparam PASS = 5;
    localparam FAIL = 6;
    // Sixteen distinct words per beat. Change the pattern on every pass.
    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : pattern
            localparam [3:0] lane = i;
            assign wd[i*32+:32] = {16'hA55A, passes, beat, lane};
        end
    endgenerate
    assign wl     = beat == 15;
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
                RESPONSE: if (bv) state <= br == 0 ? READ_ADDR : FAIL;
                READ_ADDR: if (rr) state <= READ_DATA;
                READ_DATA:
                if (dv) begin
                    if (resp != 0 || last != wl || rd != wd) state <= FAIL;
                    else if (last) begin
                        state  <= PASS;
                        passes <= passes + 1'b1;
                        beat   <= 0;
                    end else beat <= beat + 1'b1;
                end
                PASS: state <= WAIT_CAL;
                default: state <= FAIL;
            endcase
    end
endmodule
