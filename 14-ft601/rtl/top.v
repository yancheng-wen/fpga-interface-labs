module top (
    input         sys_clk,
    input         ft_clk,
    input         ft_txe_n,
    input         ft_rxf_n,
    inout  [31:0] ft_data,
    inout  [ 3:0] ft_be,
    output        ft_oe_n,
    output        ft_rd_n,
    output        ft_wr_n
);
    reg [6:0] power = 0;
    always @(posedge sys_clk) if (!power[6]) power <= power + 1'b1;
    wire rst = !power[6];
    wire [31:0] head;
    wire full, empty, drive, pop;
    wire [27:0] remaining;
    reg  [31:0] next_word = 0;
    reg  [ 4:0] holdoff = 0;
    always @(posedge sys_clk) begin
        if (rst) holdoff <= 0;
        else if (!holdoff[4]) holdoff <= holdoff + 1'b1;
        if (rst) next_word <= 0;
        else if (!full && holdoff[4]) next_word <= next_word + 1'b1;
    end
    (* ASYNC_REG="TRUE" *) reg [3:0] run = 0;
    always @(posedge ft_clk) run <= {run[2:0], !rst};
    fifo_generator_ft60x queue (
        .rst   (rst),
        .wr_clk(sys_clk),
        .rd_clk(ft_clk),
        .din   (next_word),
        .wr_en (!full && holdoff[4]),
        .rd_en (pop),
        .dout  (head),
        .full  (full),
        .empty (empty)
    );
    fifo245 bus (
        ft_clk,
        !run[3],
        ft_rxf_n,
        ft_txe_n,
        empty,
        ft_data,
        ft_oe_n,
        ft_rd_n,
        ft_wr_n,
        drive,
        pop,
        remaining
    );
    assign ft_be   = drive ? 4'hf : 4'bz;
    assign ft_data = drive ? head : 32'bz;
    monitor ila (
        .clk(ft_clk),
        .probe0({ft_rxf_n, ft_txe_n, ft_oe_n, ft_rd_n, ft_wr_n, drive, pop, empty, remaining, head})
    );
endmodule
