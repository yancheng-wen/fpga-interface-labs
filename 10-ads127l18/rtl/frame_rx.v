module frame_rx (
    input              dclk,
    input              fs,
    input      [  7:0] din,
    output reg [255:0] frame = 0,
    output reg         valid = 0
);
    reg last = 0, active = 0;
    reg [4:0] count = 0;
    reg [30:0] lane[0:7];
    integer i;
    // FSYNC rises with the first status bit. Restart immediately on a new frame.
    always @(negedge dclk) begin
        last  <= fs;
        valid <= 0;
        if (fs && !last) begin
            active <= 1;
            count  <= 1;
            for (i = 0; i < 8; i = i + 1) lane[i] <= {30'b0, din[i]};
        end else if (active) begin
            for (i = 0; i < 8; i = i + 1) begin
                lane[i] <= {lane[i][29:0], din[i]};
                if (count == 31) frame[i*32+:32] <= {lane[i], din[i]};
            end
            count <= count + 1'b1;
            if (count == 31) valid <= 1;
        end
    end
endmodule
