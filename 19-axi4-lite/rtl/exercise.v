module exercise (
    input         clk,
    input         rst,
    output [63:0] debug
);
    reg [7:0] n;
    always @(posedge clk)
        if (rst) n <= 0;
        else n <= n + 1'b1;
    wire [3:0] step = n[3:0];
    wire [31:0] addr = n[6] ? 8 : (n[5] ? 4 : 0);
    wire [31:0] payload = {4{n[7:4], 4'ha}};
    wire [3:0] mask = n[4] ? 4'b0101 : 4'hf;
    wire aw = step == (n[4] ? 3 : 1);
    wire w = step == (n[4] ? 1 : 3);
    wire ack = step == 7;
    wire read = step == 9;
    wire take = step == 13;
    wire ardy, wrdy, rrdy, bv, rv;
    wire [1:0] br, rr;
    wire [31:0] data;
    registers bank (
        clk,
        rst,
        addr,
        aw,
        ardy,
        payload,
        mask,
        w,
        wrdy,
        br,
        bv,
        ack,
        addr,
        read,
        rrdy,
        data,
        rr,
        rv,
        take
    );
    reg [15:0] count;
    reg error;
    reg [31:0] expected;
    always @(posedge clk) begin
        if (rst) begin
            count    <= 0;
            error    <= 0;
            expected <= 0;
        end else begin
            if (step == 0)
                expected<=n[6]?0:(n[4]?((expected & 32'hff00ff00) | (payload & 32'h00ff00ff)):payload);
            if ((aw && !ardy) || (w && !wrdy) || (read && !rrdy)) error <= 1;
            if (ack && (!bv || br != (n[6] ? 2 : 0))) error <= 1;
            if (take) begin
                if (!rv || data != expected || rr != (n[6] ? 2 : 0)) error <= 1;
                count <= count + 1;
            end
        end
    end
    assign debug = {error, aw, w, bv, ack, read, rv, take, br, rr, mask, count, data};
endmodule
