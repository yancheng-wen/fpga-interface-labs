module fifo245 (
    input             clk,
    input             rst,
    input             rxf_n,
    input             txe_n,
    input             empty,
    input      [31:0] command,
    output            oe_n,
    output            rd_n,
    output            wr_n,
    output            drive,
    output            pop,
    output reg [27:0] remaining
);

    localparam IDLE = 0, OE = 1, READ = 2, TURN = 3, WRITE = 4, RELEASE_BUS = 5;
    reg [2:0] state = IDLE;
    assign oe_n  = !(state == OE || state == READ);
    assign rd_n  = !(state == READ && !rxf_n);
    assign drive = state == WRITE;
    assign pop   = drive && !txe_n && !empty;
    assign wr_n  = !pop;
    // The PC submits one little-endian word count. Never advance on backpressure.
    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            remaining <= 0;
        end else begin
            case (state)
                IDLE:    if (!rxf_n) state <= OE;
                OE:      state <= READ;
                READ: begin
                    if (!rxf_n) begin
                        remaining <= command[27:0];
                        state     <= TURN;
                    end else state <= IDLE;
                end
                TURN:    state <= (remaining == 0) ? IDLE : WRITE;
                WRITE:
                if (pop) begin
                    remaining <= remaining - 1'b1;
                    if (remaining == 1) state <= RELEASE_BUS;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
