`timescale 1ns / 1ps
module ad9625_controller #(
    parameter integer        SYS_CLK_HZ               = 100_000_000,
    parameter integer        SPI_SCLK_HZ              = 100_000,
    parameter integer        CLOCK_STARTUP_DELAY_MS   = 1_000,
    parameter integer        PLL_LOCK_TIMEOUT_MS      = 10,
    parameter integer        PLL_POLL_INTERVAL_MS     = 1,
    parameter integer        INIT_RETRY_COUNT         = 3,
    parameter integer        ERROR_RETRY_DELAY_CYCLES = 1_000,
    parameter                WRITE_ONLY_BRINGUP       = 1'b0,
    parameter integer        RESET_HOLD_CYCLES        = 1_000,
    parameter integer        POST_RESET_CYCLES        = 10_000,
    parameter         [ 7:0] JESD_QUICK_CONFIG        = 8'h06,
    parameter         [ 7:0] OUTPUT_MODE              = 8'h01,
    parameter         [ 7:0] ADC_TEST_MODE            = 8'h00,
    parameter         [ 7:0] SYSREF_CONTROL           = 8'h06,
    parameter         [ 7:0] LANE_MAP_85              = 8'h56,
    parameter         [ 7:0] LANE_POWERDOWN           = 8'h60,
    parameter         [ 9:0] DDC0_NCO_WORD            = 10'h000,
    parameter         [ 9:0] DDC1_NCO_WORD            = 10'h000,
    parameter         [ 7:0] DDC0_GAIN                = 8'h00,
    parameter         [ 7:0] DDC1_GAIN                = 8'h00,
    parameter                FAST_DETECT_ENABLE       = 1'b0,
    parameter         [11:0] FAST_DETECT_UPPER        = 12'hFFF,
    parameter         [11:0] FAST_DETECT_LOWER        = 12'hF00,
    parameter         [15:0] FAST_DETECT_DWELL        = 16'd32
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        init_start,
    output reg         adc_rstb,
    output wire        adc_pwdn,
    output wire        adc_spi_csb,
    output wire        adc_spi_sclk,
    inout  wire        adc_spi_sdio,
    input  wire        cfg_valid,
    input  wire        cfg_write,
    input  wire [12:0] cfg_address,
    input  wire [ 7:0] cfg_wdata,
    output wire        cfg_ready,
    output reg         cfg_done,
    output reg  [ 7:0] cfg_rdata,
    output reg         init_done,
    output reg         init_error,
    output reg  [ 7:0] chip_id,
    output reg  [ 1:0] chip_grade,
    output reg         adc_pll_locked,
    output wire        spi_busy,
    output wire [ 3:0] debug_state,
    output wire [ 5:0] debug_init_step,
    output wire [ 7:0] debug_retry_count,
    output wire [ 7:0] debug_spi_rdata,
    output wire        debug_spi_done,
    output wire        debug_sdio_o,
    output wire        debug_sdio_oe,
    output wire        debug_sdio_i
);
    localparam [3:0] ST_CLOCK_DELAY = 4'd0;
    localparam [3:0] ST_RESET_HOLD = 4'd1;
    localparam [3:0] ST_POST_RESET = 4'd2;
    localparam [3:0] ST_INIT_ISSUE = 4'd3;
    localparam [3:0] ST_INIT_WAIT = 4'd4;
    localparam [3:0] ST_READY = 4'd5;
    localparam [3:0] ST_USER_ISSUE = 4'd6;
    localparam [3:0] ST_USER_WAIT = 4'd7;
    localparam [3:0] ST_PLL_POLL = 4'd8;
    localparam [3:0] ST_ERROR = 4'd9;
    localparam [3:0] ST_ID_ISSUE = 4'd10;
    localparam [3:0] ST_ID_WAIT = 4'd11;
    localparam [5:0] LAST_INIT_STEP = 6'd28;
    localparam integer CYCLES_PER_MS_CALC = SYS_CLK_HZ / 1_000;
    localparam integer CYCLES_PER_MS = (CYCLES_PER_MS_CALC < 1) ? 1 : CYCLES_PER_MS_CALC;
    localparam integer CLOCK_STARTUP_CYCLES_CALC = CYCLES_PER_MS * CLOCK_STARTUP_DELAY_MS;
    localparam integer CLOCK_STARTUP_CYCLES =
        (CLOCK_STARTUP_CYCLES_CALC < 1) ? 1 : CLOCK_STARTUP_CYCLES_CALC;
    localparam integer PLL_LOCK_TIMEOUT_CYCLES_CALC = CYCLES_PER_MS * PLL_LOCK_TIMEOUT_MS;
    localparam integer PLL_LOCK_TIMEOUT_CYCLES =
        (PLL_LOCK_TIMEOUT_CYCLES_CALC < 1) ? 1 : PLL_LOCK_TIMEOUT_CYCLES_CALC;
    localparam integer PLL_POLL_INTERVAL_CYCLES_CALC = CYCLES_PER_MS * PLL_POLL_INTERVAL_MS;
    localparam integer PLL_POLL_INTERVAL_CYCLES =
        (PLL_POLL_INTERVAL_CYCLES_CALC < 1) ? 1 : PLL_POLL_INTERVAL_CYCLES_CALC;
    reg [3:0] state;
    reg [31:0] wait_count;
    reg [31:0] pll_timeout_count;
    reg [5:0] init_step;
    reg [7:0] retry_count;
    reg start_latched;
    reg chip_id_valid;
    reg spi_start;
    reg init_spi_write;
    reg [12:0] init_spi_address;
    reg [7:0] init_spi_wdata;
    reg user_spi_write;
    reg [12:0] user_spi_address;
    reg [7:0] user_spi_wdata;
    wire [7:0] spi_rdata;
    wire spi_done;
    wire user_transaction = (state == ST_USER_ISSUE) || (state == ST_USER_WAIT);
    wire id_probe_transaction = (state == ST_ID_ISSUE) || (state == ST_ID_WAIT);
    wire        spi_write_cmd = user_transaction ? user_spi_write :
                                id_probe_transaction ? 1'b0 : init_spi_write;
    wire [12:0] spi_addr_cmd  = user_transaction ? user_spi_address :
                                id_probe_transaction ? 13'h001 : init_spi_address;
    wire [7:0]  spi_wdata_cmd = user_transaction ? user_spi_wdata :
                                id_probe_transaction ? 8'h00 : init_spi_wdata;
    wire spi_sdio_o;
    wire spi_sdio_oe;
    wire spi_sdio_i = adc_spi_sdio;
    assign adc_spi_sdio      = spi_sdio_oe ? spi_sdio_o : 1'bz;
    assign adc_pwdn          = 1'b0;
    assign cfg_ready         = (state == ST_READY) && !spi_busy;
    assign debug_state       = state;
    assign debug_init_step   = init_step;
    assign debug_retry_count = retry_count;
    assign debug_spi_rdata   = spi_rdata;
    assign debug_spi_done    = spi_done;
    assign debug_sdio_o      = spi_sdio_o;
    assign debug_sdio_oe     = spi_sdio_oe;
    assign debug_sdio_i      = spi_sdio_i;
    ad9625_spi_master #(
        .SYS_CLK_HZ (SYS_CLK_HZ),
        .SPI_SCLK_HZ(SPI_SCLK_HZ)
    ) spi_master_i (
        .clk        (clk),
        .rst_n      (rst_n),
        .start      (spi_start),
        .write_nread(spi_write_cmd),
        .address    (spi_addr_cmd),
        .write_data (spi_wdata_cmd),
        .read_data  (spi_rdata),
        .busy       (spi_busy),
        .done       (spi_done),
        .spi_csb    (adc_spi_csb),
        .spi_sclk   (adc_spi_sclk),
        .spi_sdio_o (spi_sdio_o),
        .spi_sdio_oe(spi_sdio_oe),
        .spi_sdio_i (spi_sdio_i)
    );
    always @* begin
        init_spi_write   = 1'b1;
        init_spi_address = 13'h0000;
        init_spi_wdata   = 8'h00;
        case (init_step)
            6'd0: begin
                init_spi_address = 13'h000;
                init_spi_wdata   = 8'h3C;
            end
            6'd1: begin
                init_spi_address = 13'h0FF;
                init_spi_wdata   = 8'h01;
            end
            6'd2: begin
                init_spi_address = 13'h000;
                init_spi_wdata   = 8'h00;
            end
            6'd3: begin
                init_spi_address = 13'h0FF;
                init_spi_wdata   = 8'h01;
            end
            6'd4: begin
                init_spi_address = 13'h080;
                init_spi_wdata   = 8'hFF;
            end
            6'd5: begin
                init_spi_address = 13'h05F;
                init_spi_wdata   = 8'h15;
            end
            6'd6: begin
                init_spi_address = 13'h0FF;
                init_spi_wdata   = 8'h01;
            end
            6'd7: begin
                init_spi_address = 13'h05E;
                init_spi_wdata   = JESD_QUICK_CONFIG;
            end
            6'd8: begin
                init_spi_address = 13'h06E;
                init_spi_wdata   = 8'h05;
            end
            6'd9: begin
                init_spi_address = 13'h085;
                init_spi_wdata   = LANE_MAP_85;
            end
            6'd10: begin
                init_spi_address = 13'h073;
                init_spi_wdata   = 8'h2B;
            end
            6'd11: begin
                init_spi_address = 13'h060;
                init_spi_wdata   = 8'h00;
            end
            6'd12: begin
                init_spi_address = 13'h03A;
                init_spi_wdata   = SYSREF_CONTROL;
            end
            6'd13: begin
                init_spi_address = 13'h014;
                init_spi_wdata   = OUTPUT_MODE;
            end
            6'd14: begin
                init_spi_address = 13'h00D;
                init_spi_wdata   = ADC_TEST_MODE;
            end
            6'd15: begin
                init_spi_address = 13'h0FF;
                init_spi_wdata   = 8'h01;
            end
            6'd16: begin
                init_spi_address = 13'h080;
                init_spi_wdata   = LANE_POWERDOWN;
            end
            6'd17: begin
                init_spi_address = 13'h05F;
                init_spi_wdata   = 8'h14;
            end
            6'd18: begin
                init_spi_address = 13'h0FF;
                init_spi_wdata   = 8'h01;
            end
            6'd26: begin
                init_spi_write   = 1'b0;
                init_spi_address = 13'h001;
                init_spi_wdata   = 8'h00;
            end
            6'd27: begin
                init_spi_write   = 1'b0;
                init_spi_address = 13'h002;
                init_spi_wdata   = 8'h00;
            end
            6'd28: begin
                init_spi_write   = 1'b0;
                init_spi_address = 13'h00A;
                init_spi_wdata   = 8'h00;
            end
            default: begin
                init_spi_write   = 1'b1;
                init_spi_address = 13'h000;
                init_spi_wdata   = 8'h00;
            end
        endcase
    end
    always @(posedge clk) begin
        if (!rst_n) begin
            state             <= ST_CLOCK_DELAY;
            wait_count        <= 32'd0;
            pll_timeout_count <= 32'd0;
            init_step         <= 6'd0;
            retry_count       <= 8'd0;
            start_latched     <= 1'b0;
            chip_id_valid     <= 1'b0;
            spi_start         <= 1'b0;
            user_spi_write    <= 1'b0;
            user_spi_address  <= 13'h0000;
            user_spi_wdata    <= 8'h00;
            adc_rstb          <= 1'b0;
            cfg_done          <= 1'b0;
            cfg_rdata         <= 8'h00;
            init_done         <= 1'b0;
            init_error        <= 1'b0;
            chip_id           <= 8'h00;
            chip_grade        <= 2'b00;
            adc_pll_locked    <= 1'b0;
        end else begin
            spi_start <= 1'b0;
            cfg_done  <= 1'b0;
            if (init_start) start_latched <= 1'b1;
            case (state)
                ST_CLOCK_DELAY: begin
                    adc_rstb          <= 1'b0;
                    init_done         <= 1'b0;
                    init_error        <= 1'b0;
                    init_step         <= 6'd0;
                    adc_pll_locked    <= 1'b0;
                    retry_count       <= 8'd0;
                    chip_id_valid     <= 1'b0;
                    pll_timeout_count <= 32'd0;
                    if (start_latched || init_start) begin
                        if (wait_count >= CLOCK_STARTUP_CYCLES - 1) begin
                            wait_count    <= 32'd0;
                            start_latched <= 1'b0;
                            state         <= ST_RESET_HOLD;
                        end else begin
                            wait_count <= wait_count + 1'b1;
                        end
                    end else begin
                        wait_count <= 32'd0;
                    end
                end
                ST_RESET_HOLD: begin
                    adc_rstb <= 1'b0;
                    if (wait_count >= RESET_HOLD_CYCLES - 1) begin
                        wait_count <= 32'd0;
                        adc_rstb   <= 1'b1;
                        state      <= ST_POST_RESET;
                    end else begin
                        wait_count <= wait_count + 1'b1;
                    end
                end
                ST_POST_RESET: begin
                    adc_rstb <= 1'b1;
                    if (wait_count >= POST_RESET_CYCLES - 1) begin
                        wait_count <= 32'd0;
                        init_step  <= 6'd0;
                        state      <= ST_INIT_ISSUE;
                    end else begin
                        wait_count <= wait_count + 1'b1;
                    end
                end
                ST_ID_ISSUE: begin
                    init_step <= 6'd26;
                    if (!spi_busy) begin
                        spi_start <= 1'b1;
                        state     <= ST_ID_WAIT;
                    end
                end
                ST_ID_WAIT: begin
                    if (spi_done) begin
                        chip_id <= spi_rdata;
                        if (spi_rdata == 8'h41) begin
                            chip_id_valid <= 1'b1;
                            init_error    <= 1'b0;
                            init_step     <= 6'd4;
                            state         <= ST_INIT_ISSUE;
                        end else begin
                            chip_id_valid  <= 1'b0;
                            init_done      <= 1'b0;
                            init_error     <= 1'b1;
                            adc_pll_locked <= 1'b0;
                            wait_count     <= 32'd0;
                            init_step      <= 6'd4;
                            state          <= ST_INIT_ISSUE;
                        end
                    end
                end
                ST_INIT_ISSUE: begin
                    if (!spi_busy) begin
                        spi_start <= 1'b1;
                        state     <= ST_INIT_WAIT;
                    end
                end
                ST_INIT_WAIT: begin
                    if (spi_done) begin
                        if (init_step == 6'd26) begin
                            chip_id       <= spi_rdata;
                            chip_id_valid <= (spi_rdata == 8'h41);
                        end else if (init_step == 6'd27) begin
                            chip_grade <= spi_rdata[5:4];
                        end else if (init_step == 6'd28) begin
                            adc_pll_locked <= chip_id_valid && spi_rdata[7];
                        end
                        if (init_step == 6'd3) begin
                            init_step <= 6'd26;
                            state     <= ST_ID_ISSUE;
                        end else if (init_step == LAST_INIT_STEP) begin
                            if (chip_id_valid && spi_rdata[7]) begin
                                init_done  <= 1'b1;
                                init_error <= 1'b0;
                                state      <= ST_READY;
                            end else if (WRITE_ONLY_BRINGUP && !chip_id_valid) begin
                                init_done      <= 1'b1;
                                init_error     <= 1'b1;
                                adc_pll_locked <= 1'b0;
                                state          <= ST_READY;
                            end else if (!chip_id_valid ||
                                         (pll_timeout_count >= PLL_LOCK_TIMEOUT_CYCLES-1)) begin
                                if (retry_count < INIT_RETRY_COUNT) begin
                                    retry_count       <= retry_count + 1'b1;
                                    pll_timeout_count <= 32'd0;
                                    wait_count        <= 32'd0;
                                    init_step         <= 6'd0;
                                    init_error        <= 1'b0;
                                    chip_id           <= 8'h00;
                                    chip_grade        <= 2'b00;
                                    chip_id_valid     <= 1'b0;
                                    adc_pll_locked    <= 1'b0;
                                    state             <= ST_RESET_HOLD;
                                end else begin
                                    init_error     <= 1'b1;
                                    adc_pll_locked <= 1'b0;
                                    state          <= ST_ERROR;
                                end
                            end else begin
                                wait_count <= 32'd0;
                                state      <= ST_PLL_POLL;
                            end
                        end else if (init_step == 6'd18) begin
                            init_step <= 6'd26;
                            state     <= ST_INIT_ISSUE;
                        end else begin
                            init_step <= init_step + 1'b1;
                            state     <= ST_INIT_ISSUE;
                        end
                    end
                end
                ST_PLL_POLL: begin
                    if (wait_count >= PLL_POLL_INTERVAL_CYCLES - 1) begin
                        wait_count <= 32'd0;
                        if (pll_timeout_count <= 32'hFFFF_FFFF - PLL_POLL_INTERVAL_CYCLES)
                            pll_timeout_count <= pll_timeout_count + PLL_POLL_INTERVAL_CYCLES;
                        else pll_timeout_count <= 32'hFFFF_FFFF;
                        init_step <= LAST_INIT_STEP;
                        state     <= ST_INIT_ISSUE;
                    end else begin
                        wait_count <= wait_count + 1'b1;
                    end
                end
                ST_READY: begin
                    if (cfg_valid && cfg_ready) begin
                        user_spi_write   <= cfg_write;
                        user_spi_address <= cfg_address;
                        user_spi_wdata   <= cfg_wdata;
                        state            <= ST_USER_ISSUE;
                    end
                end
                ST_USER_ISSUE: begin
                    if (!spi_busy) begin
                        spi_start <= 1'b1;
                        state     <= ST_USER_WAIT;
                    end
                end
                ST_USER_WAIT: begin
                    if (spi_done) begin
                        cfg_rdata <= spi_rdata;
                        cfg_done  <= 1'b1;
                        state     <= ST_READY;
                    end
                end
                ST_ERROR: begin
                    adc_rstb       <= 1'b1;
                    init_done      <= 1'b0;
                    init_error     <= 1'b1;
                    adc_pll_locked <= 1'b0;
                    if (wait_count >= ERROR_RETRY_DELAY_CYCLES - 1) begin
                        wait_count    <= 32'd0;
                        init_step     <= 6'd0;
                        chip_id_valid <= 1'b0;
                        state         <= ST_RESET_HOLD;
                    end else begin
                        wait_count <= wait_count + 1'b1;
                    end
                end
                default: state <= ST_CLOCK_DELAY;
            endcase
        end
    end
endmodule
