`timescale 1ns/1ps
module tb;
 reg clk=0,rst=1,ready=0;
 always #3.2 clk=~clk;
 wire [63:0] data; wire [7:0] keep; wire valid,last; wire [31:0] seq;
 udp_source #(.GAP(4)) dut(clk,rst,ready,data,keep,valid,last,seq);
 integer f,t=0,n=0;
 reg stall=0;
 reg [72:0] held;
 initial begin
   f=$fopen("trace.csv","w");
   $fdisplay(f,"cycle,valid,ready,last,seq,data,keep");
   repeat(3) @(negedge clk);rst=0;
 end
 always @(posedge clk) begin
   t<=t+1; ready<=t%5!=2;
   if(t>150) $fatal;
   if(!rst) begin
    $fdisplay(f,"%0d,%0d,%0d,%0d,%0d,%016h,%02h",t,valid,ready,last,seq,data,keep);
    if(stall && (!valid || held!=={data,keep,last})) $fatal;
    stall<=valid&&!ready;held<={data,keep,last};
    if(valid&&ready) begin
      if(last!==(n%10==9)||keep!==(last?8'h03:8'hff)||seq!==n/10) $fatal;
      n=n+1;
      if(n==30) begin $display("PASS: three packets with stalls");$fclose(f);$finish;end
    end
   end
 end
endmodule
