`timescale 1ns/1ps
module gmii_bridge(input clk,input [4:0] rise,fall,output reg [7:0] rx,output reg dv,err,
 output [4:0] first,second);
 always @(posedge clk) begin
  rx<={fall[3:0],rise[3:0]};dv<=rise[4];err<=rise[4]^fall[4];
 end
 assign first={dv,rx[3:0]};
 assign second={dv^err,rx[7:4]};
endmodule
