module pipeline (
    input             clk,
    output     [15:0] phase,
    output     [15:0] sample,
    output            valid,
    output reg        cfg = 0
);
    reg [5:0] warmup = 0;
    always @(posedge clk) begin
        if (!warmup[5]) warmup <= warmup + 1'b1;
        cfg <= warmup == 30;
    end
    dds_compiler_0 dds (
        .aclk                (clk),
        .s_axis_config_tvalid(cfg),
        .s_axis_config_tdata (32'h00000400),
        .m_axis_data_tvalid  (valid),
        .m_axis_data_tdata   (sample),
        .m_axis_phase_tvalid (),
        .m_axis_phase_tdata  (phase)
    );
endmodule
