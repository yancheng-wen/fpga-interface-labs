module exercise (
    input         clk,
    input         rst,
    output [63:0] debug
);
    reg [7:0] n;
    always @(posedge clk)
        if (rst) n <= 0;
        else n <= n + 1'b1;
    reg [31:0] seq, count;
    reg error;
    wire valid, last, ready;
    wire [31:0] data;
    wire accept = n[2] || n[0];
    axis_buffer stage (
        clk,
        rst,
        seq,
        1'b1,
        &seq[3:0],
        ready,
        data,
        valid,
        last,
        accept
    );
    always @(posedge clk) begin
        if (rst) begin
            seq   <= 0;
            count <= 0;
            error <= 0;
        end else begin
            if (ready) seq <= seq + 1;
            if (valid && accept) begin
                if (data != count || last != (&count[3:0])) error <= 1;
                count <= count + 1;
            end
        end
    end
    assign debug = {error, valid, accept, last, count[27:0], data};
endmodule
