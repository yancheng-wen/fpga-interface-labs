`timescale 1ns / 1ps
module gmii_bridge (
    input            clk,
    input      [4:0] rise,
    input      [4:0] fall,
    output reg [7:0] rx,
    output reg       dv,
    output reg       err,
    input      [7:0] tx,
    input            en,
    input            tx_error,
    output     [4:0] first,
    output     [4:0] second
);

    always @(posedge clk) begin
        rx  <= {fall[3:0], rise[3:0]};
        dv  <= rise[4];
        err <= rise[4] ^ fall[4];
    end
    assign first  = {en, tx[3:0]};
    assign second = {en ^ tx_error, tx[7:4]};
endmodule
