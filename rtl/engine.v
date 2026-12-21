`timescale 1ns / 1ps
module pixels (
    input             clk,
    input             rst,
    input      [27:0] link,
    output     [23:0] abc,
    output            valid,
    output reg [11:0] column,
    output reg [11:0] line_no
);
    wire f = link[19], l = link[18];
    assign valid = f && l && link[20];
    assign abc   = {link[26:25], link[17:12], link[24:23], link[11:6], link[22:21], link[5:0]};
    reg was_line;

    always @(posedge clk) begin
        if (rst || !f) begin
            line_no  <= 0;
            column   <= 0;
            was_line <= 0;
        end else begin
            was_line <= l;
            if (was_line && !l) line_no <= line_no + 1'b1;
            if (!l) column <= 0;
            else if (valid) column <= column + 1'b1;
        end
    end
endmodule
