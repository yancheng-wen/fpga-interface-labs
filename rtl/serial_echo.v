module serial_echo #(
    parameter DIV = 868
) (
    input            clk,
    input            rx,
    output reg       tx = 1,
    de = 0,
    output reg [7:0] last = 0,
    output reg       ok = 0,
    bad = 0
);
    (* ASYNC_REG="TRUE" *) reg [1:0] sync = 3;
    localparam IDLE=0,CHECK=1,DATA=2,STOP=3,QUIET=4,GUARD=5,SEND=6,RELEASE_BUS=7;
    reg [ 2:0] state = IDLE;
    reg [ 3:0] pos = 0;
    reg [15:0] timer = 0;
    reg [ 7:0] value = 0;
    reg [ 9:0] packet = 1023;
    always @(posedge clk) begin
        sync <= {sync[0], rx};
        ok   <= 0;
        bad  <= 0;
        if (timer != 0) timer <= timer - 1'b1;
        else begin
            timer <= DIV - 1;
            case (state)
                IDLE: begin
                    timer <= 0;
                    if (!sync[1]) begin
                        timer <= DIV / 2 - 1;
                        state <= CHECK;
                    end
                end
                CHECK: begin
                    pos <= 0;
                    if (!sync[1]) state <= DATA;
                    else begin
                        state <= IDLE;
                        timer <= 0;
                    end
                end
                DATA: begin
                    value[pos[2:0]] <= sync[1];
                    pos             <= pos + 1'b1;
                    if (pos == 7) state <= STOP;
                end
                STOP: begin
                    if (sync[1]) begin
                        last  <= value;
                        ok    <= 1;
                        state <= QUIET;
                    end else begin
                        bad   <= 1;
                        state <= IDLE;
                        timer <= 0;
                    end
                end
                // Give the peer time to release the line before driving it.
                QUIET: begin
                    if (sync[1]) begin
                        de     <= 1;
                        state  <= GUARD;
                        packet <= {1'b1, last, 1'b0};
                        pos    <= 0;
                    end else state <= IDLE;
                end
                GUARD, SEND: begin
                    tx  <= packet[pos];
                    pos <= pos + 1'b1;
                    if (pos == 9) state <= RELEASE_BUS;
                    else state <= SEND;
                end
                RELEASE_BUS: begin
                    de    <= 0;
                    state <= IDLE;
                    timer <= 0;
                end
            endcase
        end
    end
endmodule
