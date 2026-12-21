`timescale 1ns/1ps
module tb;
 reg clk=0;always #4 clk=~clk;
 reg [4:0] a,b;wire [4:0] u,v;wire [7:0] rx;wire dv,err;
 gmii_bridge dut(clk,a,b,rx,dv,err,u,v);
 integer f,i;
 initial begin
   f=$fopen("trace.csv","w");$fdisplay(f,"cycle,ctl_up,ctl_dn,dv,err,rx,tx");
   for(i=0;i<1024;i=i+1) begin
    a={i[0],i[5:2]};b={i[0]^i[1],i[9:6]};
    @(negedge clk);
    if({rx,dv,err}!=={i[9:2],i[0],i[1]} || u!==a || v!==b) $fatal;
    $fdisplay(f,"%0d,%0d,%0d,%0d,%0d,%02h,%02h",i[9:0],a[4],b[4],dv,err,rx,{v[3:0],u[3:0]});
   end
   $display("PASS: 1024 combinations");$fclose(f);$finish;
 end
endmodule
