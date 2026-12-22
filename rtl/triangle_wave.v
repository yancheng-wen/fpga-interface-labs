module triangle_wave (
    input             clk,
    input             enable,
    output reg [13:0] code = 8192
);
    reg [9:0] phase = 0;
    // Each code is held for several DAC clock edges.
    reg [3:0] hold_count = 0;
    always @(posedge clk) begin
        if (!enable) begin
            code       <= 8192;
            phase      <= 0;
            hold_count <= 0;
        end else begin
            hold_count <= hold_count + 1'b1;
            if (hold_count == 15) begin
                phase <= phase + 1'b1;
                code  <= 14'd6144 + {phase[8:0] ^ {9{phase[9]}}, 3'b0};
            end
        end
    end
endmodule
