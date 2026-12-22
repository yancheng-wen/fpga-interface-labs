module word_align (
    input             clk,
    input             rst,
    input      [ 1:0] fco,
    input      [ 1:0] hi,
    input      [ 1:0] lo,
    output reg [15:0] data,
    output reg        valid
);
    reg [1:0] last;
    reg [2:0] count;
    reg [7:0] upper, lower;
    always @(posedge clk) begin
        valid <= 0;
        last  <= fco;
        if (rst) begin
            count <= 0;
            last  <= 2'b11;
        end else if (last == 0 && fco == 3) begin
            upper <= {6'd0, hi};
            lower <= {6'd0, lo};
            count <= 1;
        end else if (count != 0) begin
            if (fco != ((count == 1) ? 3 : 0)) count <= 0;
            else if (count == 3) begin
                data  <= {upper[5:0], hi, lower[5:0], lo};
                valid <= 1;
                count <= 0;
            end else begin
                upper <= {upper[5:0], hi};
                lower <= {lower[5:0], lo};
                count <= count + 1;
            end
        end
    end
endmodule
