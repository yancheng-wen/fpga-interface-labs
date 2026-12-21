`timescale 1ns / 1ps
module tb;
    reg clk = 0, rstn = 0;
    always #4 clk = ~clk;
    reg [3:0] awid = 0;
    reg [63:0] awaddr = 0;
    reg [7:0] awlen = 0;
    reg [2:0] awsize = 0;
    reg [1:0] awburst = 0;
    reg awvalid = 0;
    wire awready;
    reg [127:0] wdata = 0;
    reg [15:0] wstrb = 0;
    reg wvalid = 0;
    reg wlast = 0;
    wire wready;
    wire [3:0] bid;
    wire [1:0] bresp;
    wire bvalid;
    reg bready = 0;
    reg [3:0] arid = 0;
    reg [63:0] araddr = 0;
    reg [7:0] arlen = 0;
    reg [2:0] arsize = 0;
    reg [1:0] arburst = 0;
    reg arvalid = 0;
    wire arready;
    wire [127:0] rdata;
    wire rvalid;
    wire rlast;
    wire [3:0] rid;
    wire [1:0] rresp;
    reg rready = 0;
    window_ram dut (
        clk,
        rstn,
        awid,
        awaddr,
        awlen,
        awsize,
        awburst,
        awvalid,
        awready,
        wdata,
        wstrb,
        wvalid,
        wlast,
        wready,
        bid,
        bresp,
        bvalid,
        bready,
        arid,
        araddr,
        arlen,
        arsize,
        arburst,
        arvalid,
        arready,
        rdata,
        rvalid,
        rlast,
        rid,
        rresp,
        rready
    );
    integer i, t = 0, f;

    initial begin
        f = $fopen("trace.csv", "w");
        $fdisplay(f, "cycle,awvalid,wvalid,wlast,bvalid,arvalid,rvalid,rready,rlast,error");
    end

    always @(posedge clk) begin
        if (rstn)
            $fdisplay(
                f,
                "%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d",
                t,
                awvalid,
                wvalid,
                wlast,
                bvalid,
                arvalid,
                rvalid,
                rready,
                rlast,
                (bvalid && bresp != 0) || (rvalid && rresp != 0)
            );
        t <= t + 1;
        if (t > 180) $fatal;
    end
    task write;
        input [63:0] base;
        input [1:0] status;
        begin
            awid    = 3;
            awaddr  = base;
            awlen   = 15;
            awsize  = 4;
            awburst = 1;
            awvalid = 1;
            @(negedge clk);
            awvalid = 0;
            for (i = 0; i < 16; i = i + 1) begin
                wvalid = 1;
                wlast  = i == 15;
                wdata  = {4{i}};
                wstrb  = 16'hffff;
                if (!wready) $fatal;
                @(negedge clk);
            end
            wvalid = 0;
            wlast  = 0;
            if (!bvalid || bresp !== status || bid !== 3) $fatal;
            bready = 1;
            @(negedge clk);
            bready = 0;
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rstn = 1;
        write(0, 0);
        arid    = 7;
        arlen   = 15;
        arsize  = 4;
        arburst = 1;
        arvalid = 1;
        @(negedge clk);
        arvalid = 0;
        for (i = 0; i < 16; i = i + 1) begin
            wait (rvalid);
            @(negedge clk);
            if (i == 5)
                repeat (3) begin
                    if (!rvalid || rdata !== {4{i}}) $fatal;
                    @(negedge clk);
                end
            if (!rvalid || rresp !== 0 || rid !== 7 || rdata !== {4{i}} || rlast !== (i == 15))
                $fatal;
            rready = 1;
            @(negedge clk);
            rready = 0;
        end
        write(4096, 2);
        $display("PASS: 16 beats, stall, IDs, last and invalid address");
        $fclose(f);
        $finish;
    end
endmodule
