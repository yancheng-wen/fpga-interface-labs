`timescale 1ns / 1ps
module tb;
    reg clk = 0, reset_n = 0;
    always #5 clk = ~clk;
    wire hann, valid, last;
    wire [ 7:0] bin;
    wire [63:0] spectrum;
    pipeline dut (
        clk,
        reset_n,
        hann,
        bin,
        spectrum,
        valid,
        last
    );
    function real unpack_fp;
        input [31:0] x;
        integer e;
        begin
            e = x[30:23];
            unpack_fp=(e==0)?0.0:(1.0+x[22:0]/8388608.0)*(2.0**(e-127))*(x[31]?-1.0:1.0);
        end
    endfunction
    integer f, i = 0;
    integer first[0:127];
    real re, im;
    integer amp;
    initial begin
        f = $fopen("trace.csv", "w");
        repeat (24) @(negedge clk);
        reset_n = 1;
        #500000 $fatal;
    end
    always @(negedge clk)
        if (reset_n && valid) begin
            if (bin !== i[7:0] || last !== (&bin) || hann !== i[8] || ^spectrum === 1'bx) $fatal;
            re  = unpack_fp(spectrum[31:0]);
            im  = unpack_fp(spectrum[63:32]);
            amp = $rtoi($sqrt(re * re + im * im));
            if (bin < 128) begin
                if (!hann) first[bin] = amp;
                else begin
                    $fdisplay(f, "%d,%d,%d,%d", bin, first[bin], amp, 2 * amp);
                    if(bin==17 && (first[bin]<900000 || first[bin]>1100000 || amp<600000 || amp>700000))
                        $fatal;
                    if (bin == 24 && amp * 20 >= first[bin]) $fatal;
                end
            end
            if (i == 511) begin
                $display("PASS: two spectra, indices, peak and leakage");
                $finish;
            end
            i = i + 1;
        end
endmodule
