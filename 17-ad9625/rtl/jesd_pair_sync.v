`timescale 1ns / 1ps
module jesd_pair_sync (
    input  wire clk,
    input  wire rst_n,
    input  wire sysref,
    input  wire ready_a,
    input  wire ready_b,
    output reg  sync_n = 0
);
    (* ASYNC_REG = "TRUE" *) reg sysref_meta = 0, sysref_sync = 0;
    reg sysref_previous = 0;
    reg [2:0] edge_age = 7;
    wire rising = sysref_sync && !sysref_previous;
    always @(posedge clk) begin
        if (!rst_n) begin
            sysref_meta     <= 0;
            sysref_sync     <= 0;
            sysref_previous <= 0;
            edge_age        <= 7;
            sync_n          <= 0;
        end else begin
            sysref_meta     <= sysref;
            sysref_sync     <= sysref_meta;
            sysref_previous <= sysref_sync;
            if (rising) edge_age <= 0;
            else if (edge_age != 7) edge_age <= edge_age + 1'b1;
            if (!ready_a || !ready_b) sync_n <= 0;
            else if (!sync_n && edge_age == 1) sync_n <= 1;
        end
    end
endmodule
