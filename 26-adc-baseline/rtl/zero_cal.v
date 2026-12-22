module zero_cal (
    input                    clk,
    input                    rst,
    input                    start,
    input                    valid,
    input  signed     [15:0] sample,
    output reg signed [15:0] baseline,
    output reg signed [15:0] corrected,
    output reg               busy,
    output reg               tick
);
    reg signed [26:0] sum;
    reg [10:0] count;
    wire signed [26:0] next_sum = sum + sample;
    wire signed [16:0] delta = sample - baseline;
    always @(posedge clk) begin
        tick <= 0;
        if (rst || start) begin
            busy      <= 1;
            sum       <= 0;
            count     <= 0;
            corrected <= 0;
            if (rst) baseline <= 0;
        end else if (valid) begin
            if (busy) begin
                sum   <= next_sum;
                count <= count + 1'b1;
                if (&count) begin
                    baseline <= next_sum >>> 11;
                    busy     <= 0;
                end
            end else begin
                tick <= 1;
                if (delta > 32767) corrected <= 16'sh7fff;
                else if (delta < -32768) corrected <= 16'sh8000;
                else corrected <= delta[15:0];
            end
        end
    end
endmodule
