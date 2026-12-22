`timescale 1ns / 1ps
module adc_cfg (
    input  clk,
    input  rst,
    input  aligned,
    output cs,
    output sclk,
    output din,
    output test_on,
    output stream
);
    reg [4:0] index = 0;
    reg [15:0] word;
    reg [19:0] timer = 0;
    reg busy = 0;
    wire done;
    assign test_on = index == 18;
    assign stream  = index == 20;
    wire start = !rst && !busy && !stream && (!test_on || aligned) && timer == 0;
    serial_write #(
        .BITS(16),
        .HALF(50)
    ) tx (
        clk,
        rst,
        start,
        word,
        cs,
        sclk,
        din,
        done
    );

    always @*
        case (index)
            0: word = 16'h0000;
            1: word = 16'h0100;
            2: word = 16'h0303;
            3: word = 16'h2503;
            4: word = 16'h2900;
            5: word = 16'h2b03;
            6: word = 16'h3D00;
            7: word = 16'h3F00;
            8: word = 16'h4000;
            9: word = 16'h4208;
            10: word = 16'h4A01;
            11: word = 16'h5801;
            12: word = 16'h0240;
            13: word = 16'hD581;
            14: word = 16'hD70C;
            15: word = 16'hD820;
            16: word = 16'h3F2A;
            17: word = 16'h40A8;
            18: word = 16'h2500;
            19: word = 16'h2b00;
            default: word = 0;
        endcase

    always @(posedge clk)
        if (rst) begin
            index <= 0;
            timer <= 100000;
            busy  <= 0;
        end else if (start) busy <= 1;
        else if (done) begin
            busy  <= 0;
            index <= index + 1'b1;
            timer <= 1000;
        end else if (timer != 0) timer <= timer - 1'b1;
endmodule
