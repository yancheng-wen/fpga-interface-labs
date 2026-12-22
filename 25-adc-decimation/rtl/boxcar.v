module boxcar (
    input                    clk,
    input                    rst,
    input                    valid,
    input  signed     [15:0] sample,
    output reg signed [15:0] mean,
    output reg               tick
);
    reg signed [15:0] history[0:7];
    reg signed [19:0] sum;
    reg [2:0] ptr;
    reg filled;
    wire signed [19:0] updated = sum + sample - (filled ? history[ptr] : 16'sd0);
    always @(posedge clk) begin
        tick <= 0;
        if (rst) begin
            ptr    <= 0;
            sum    <= 0;
            mean   <= 0;
            filled <= 0;
        end else if (valid) begin
            history[ptr] <= sample;
            sum          <= updated;
            ptr          <= ptr + 1'b1;
            if (ptr == 7) filled <= 1;
            // Keep every fourth complete window, starting at sample eight.
            if (filled || ptr == 7) begin
                mean <= updated >>> 3;
                tick <= ptr[1:0] == 3;
            end
        end
    end
endmodule
