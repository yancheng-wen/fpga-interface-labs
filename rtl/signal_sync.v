`timescale 1ns / 1ps
module signal_sync (
    input  wire sys_clk,
    input  wire signal_in,
    output reg  sync_out
);
    reg [02:00] r_signal_in;
    always @(posedge sys_clk or negedge signal_in) begin
        if (signal_in == 1'b0) begin
            r_signal_in <= 3'b000;
        end else begin
            r_signal_in <= {1'b1, r_signal_in[02:01]};
        end
    end
    always @(posedge sys_clk) begin
        sync_out <= r_signal_in[0];
    end
endmodule
