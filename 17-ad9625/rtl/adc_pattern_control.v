`timescale 1ns / 1ps
module adc_pattern_control (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        request_toggle,
    input  wire [ 7:0] requested_pattern,
    input  wire        ready_a,
    input  wire        ready_b,
    input  wire        done_a,
    input  wire        done_b,
    input  wire [ 7:0] rdata_a,
    input  wire [ 7:0] rdata_b,
    output reg         cfg_valid = 0,
    output wire        cfg_write,
    output wire [12:0] cfg_address,
    output wire [ 7:0] cfg_data,
    output reg         busy = 0,
    ack_toggle = 0,
    output reg  [ 7:0] error = 0,
    output reg  [ 7:0] pattern = 0
);
    (* ASYNC_REG = "TRUE" *) reg [2:0] request_sync = 0;
    reg request_seen = 0, got_a = 0, got_b = 0;
    reg [ 2:0] state = 0;
    reg [ 1:0] step = 0;
    reg [ 7:0] target = 0;
    reg [25:0] timeout = 0;
    assign cfg_write   = step != 2;
    assign cfg_address = step == 1 ? 13'h0ff : 13'h00d;
    assign cfg_data    = step == 1 ? 8'h01 : target;
    always @(posedge clk) begin
        request_sync <= {request_sync[1:0], request_toggle};
        cfg_valid    <= 0;
        if (!rst_n) begin
            state        <= 0;
            busy         <= 0;
            ack_toggle   <= 0;
            request_seen <= 0;
            request_sync <= 0;
            pattern      <= 0;
            error        <= 0;
            timeout      <= 0;
        end else begin
            if (busy) timeout <= timeout + 1;
            if (busy && timeout == 30000000) begin
                error      <= 8'h80;
                busy       <= 0;
                ack_toggle <= request_seen;
                state      <= 0;
            end else
                case (state)
                    0:
                    if (request_sync[2] != request_seen) begin
                        request_seen <= request_sync[2];
                        target       <= requested_pattern;
                        busy         <= 1;
                        error        <= 0;
                        timeout      <= 0;
                        step         <= 0;
                        state        <= 1;
                    end
                    1:
                    if (ready_a && ready_b) begin
                        cfg_valid <= 1;
                        got_a     <= 0;
                        got_b     <= 0;
                        state     <= 2;
                    end
                    2: begin
                        if (done_a) got_a <= 1;
                        if (done_b) got_b <= 1;
                        if ((got_a || done_a) && (got_b || done_b)) begin
                            if (step == 2) begin
                                if (rdata_a != target || rdata_b != target) error <= 8'h01;
                                else pattern <= target;
                                state      <= 0;
                                busy       <= 0;
                                ack_toggle <= request_seen;
                            end else begin
                                step  <= step + 1;
                                state <= 1;
                            end
                        end
                    end
                endcase
        end
    end
endmodule
