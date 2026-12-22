module registers (
    input             clk,
    input             rst,
    input      [31:0] awaddr,
    input             awvalid,
    output            awready,
    input      [31:0] wdata,
    input      [ 3:0] wstrb,
    input             wvalid,
    output            wready,
    output reg [ 1:0] bresp,
    output reg        bvalid,
    input             bready,
    input      [31:0] araddr,
    input             arvalid,
    output            arready,
    output reg [31:0] rdata,
    output reg [ 1:0] rresp,
    output reg        rvalid,
    input             rready
);
    reg [31:0] address, payload, control, period;
    reg [3:0] mask;
    reg have_addr, have_data;
    assign awready = !have_addr && !bvalid;
    assign wready  = !have_data && !bvalid;
    assign arready = !rvalid;
    integer i;
    // Capture address and data independently. Commit once both slots are full.
    always @(posedge clk) begin
        if (rst) begin
            have_addr <= 0;
            have_data <= 0;
            bvalid    <= 0;
            rvalid    <= 0;
            control   <= 0;
            period    <= 0;
        end else begin
            if (awvalid && awready) begin
                address   <= awaddr;
                have_addr <= 1;
            end
            if (wvalid && wready) begin
                payload   <= wdata;
                mask      <= wstrb;
                have_data <= 1;
            end
            if (bvalid && bready) bvalid <= 0;
            if (have_addr && have_data) begin
                have_addr <= 0;
                have_data <= 0;
                bvalid    <= 1;
                bresp     <= (address == 0 || address == 4) ? 0 : 2;
                for (i = 0; i < 4; i = i + 1)
                if (mask[i]) begin
                    if (address == 0) control[i*8+:8] <= payload[i*8+:8];
                    if (address == 4) period[i*8+:8] <= payload[i*8+:8];
                end
            end
            if (rvalid && rready) rvalid <= 0;
            if (arvalid && arready) begin
                rvalid <= 1;
                rresp  <= 0;
                case (araddr)
                    0: rdata <= control;
                    4: rdata <= period;
                    default: begin
                        rdata <= 0;
                        rresp <= 2;
                    end
                endcase
            end
        end
    end
endmodule
