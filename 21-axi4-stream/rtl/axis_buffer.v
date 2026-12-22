module axis_buffer (
    input             clk,
    input             rst,
    input      [31:0] s_data,
    input             s_valid,
    input             s_last,
    output            s_ready,
    output reg [31:0] m_data,
    output reg        m_valid,
    output reg        m_last,
    input             m_ready
);
    // Accept a new beat when empty or while the previous beat exits.
    assign s_ready = !m_valid || m_ready;
    always @(posedge clk) begin
        if (rst) m_valid <= 0;
        else if (s_ready) begin
            m_valid <= s_valid;
            if (s_valid) begin
                m_data <= s_data;
                m_last <= s_last;
            end
        end
    end
endmodule
