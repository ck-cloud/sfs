`timescale 1ns / 1ps
// ============================================================================
// Dual AD4000 driver for XC7Z010
// clk_sys = 50 MHz: programmable sample-period scheduler and DSP data output
// clk_adc = 200 MHz: ADC interface timing engine
//
// VIO = 3.3 V. Target maximum: 2 MSPS (sample_period = 25 sys_clk cycles).
// AD4000 CS-mode 4-wire Turbo operation:
//   * Configure register 0x02 (Turbo Enable, bit[1]) at power-up.
//   * CNV rising edge starts conversion; CNV remains high through readback.
//   * After tQUIET1=190 ns, SDI goes low and 16 SCK falling edges read the
//     PREVIOUS conversion result.
//   * SDI returns high, then CNV goes low until the next conversion.
//   * SCK = 100 MHz (10 ns period), derived by toggling on each 200 MHz edge.
//   * tQUIET2 >=60 ns is met with large margin at 2 MSPS.
//
// Important: Turbo mode readback is one conversion behind. The first read is
// discarded. No status bits are enabled.
// ============================================================================

module ad4000_driver(
    input              clk_sys,
    input              clk_adc,
    input              rst_n,
    input      [15:0]  sample_period,

    output reg         adc1_cnv,
    output reg         adc1_sck,
    output wire        adc1_sdi,
    input              adc1_sdo,

    output reg         adc2_cnv,
    output reg         adc2_sck,
    output wire        adc2_sdi,
    input              adc2_sdo,

    output reg [15:0]  adc1_data,
    output reg [15:0]  adc2_data,
    output reg         adc_valid,

    // Dedicated debug taps for the existing ila_tvg instance.
    output wire        debug_init_done,
    output wire [3:0]  debug_state,
    output wire [15:0] debug_sample_period,
    output wire [15:0] debug_adc1_data,
    output wire [15:0] debug_adc2_data
);

localparam [15:0] MIN_SAMPLE_PERIOD = 16'd25;
localparam [15:0] INIT_CONFIG_WORD  = 16'h1402; // WEN=0, WRITE, addr=0x14; data=0x02
localparam [14:0] POWERUP_WAIT      = 15'd20000; // 100 us at 200 MHz

wire [15:0] effective_period =
    (sample_period >= MIN_SAMPLE_PERIOD) ? sample_period : MIN_SAMPLE_PERIOD;

reg sdi1_reg, sdi2_reg;
assign adc1_sdi = sdi1_reg;
assign adc2_sdi = sdi2_reg;

// --------------------------------------------------------------------------
// ADC clock-domain reset release
// --------------------------------------------------------------------------
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [1:0] adc_reset_sync;
always @(posedge clk_adc or negedge rst_n) begin
    if (!rst_n)
        adc_reset_sync <= 2'b00;
    else
        adc_reset_sync <= {adc_reset_sync[0], 1'b1};
end
wire adc_rst_n = adc_reset_sync[1];

// --------------------------------------------------------------------------
// 50 MHz programmable sampling scheduler, enabled only after ADC init.
// --------------------------------------------------------------------------
reg init_done;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [1:0] init_done_sync;
always @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n)
        init_done_sync <= 2'b00;
    else
        init_done_sync <= {init_done_sync[0], init_done};
end

reg [15:0] sample_timer;
reg [15:0] sample_period_active;
reg        sample_req_toggle;
wire sample_period_expired =
    (sample_timer >= (sample_period_active - 16'd1));

always @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
        sample_timer         <= 16'd0;
        sample_period_active <= 16'd125;
        sample_req_toggle    <= 1'b0;
    end else if (!init_done_sync[1]) begin
        sample_timer         <= 16'd0;
        sample_period_active <= effective_period;
        sample_req_toggle    <= 1'b0;
    end else if (sample_period_expired) begin
        sample_timer         <= 16'd0;
        sample_period_active <= effective_period;
        sample_req_toggle    <= ~sample_req_toggle;
    end else begin
        sample_timer <= sample_timer + 1'b1;
    end
end

// --------------------------------------------------------------------------
// 200 MHz state machine
// --------------------------------------------------------------------------
localparam [3:0]
    ST_POWERUP_WAIT = 4'd0,
    ST_INIT_START   = 4'd1,
    ST_INIT_WAIT    = 4'd2,
    ST_INIT_RISE    = 4'd3,
    ST_INIT_FALL    = 4'd4,
    ST_IDLE         = 4'd5,
    ST_QUIET1       = 4'd6,
    ST_READ_DELAY   = 4'd7,
    ST_READ_RISE    = 4'd8,
    ST_READ_FALL    = 4'd9,
    ST_READ_END     = 4'd10,
    ST_INIT_QUIET2  = 4'd11,
    ST_INIT_CNV_HIGH = 4'd12;

reg [3:0] state;
reg [14:0] powerup_count;
reg [5:0] init_bit_count;
reg [4:0] init_quiet2_count;
reg [1:0] init_cnv_high_count;
reg [15:0] init_shift;
reg [5:0] quiet1_count;
reg [1:0] read_delay_count;
reg [4:0] bit_count;

reg [15:0] shift_reg1, shift_reg2;
reg [15:0] adc1_data_hold, adc2_data_hold;
reg        warmup_done;
reg        result_toggle;
// ADC-domain copy of the 50 MHz diagnostic bus.  It is not used by the
// converter state machine; the request toggle is its validity handshake.
reg [15:0] sample_period_dbg_meta;
reg [15:0] sample_period_dbg;

assign debug_init_done     = init_done;
assign debug_state         = state;
assign debug_sample_period = sample_period_dbg;
assign debug_adc1_data     = adc1_data_hold;
assign debug_adc2_data     = adc2_data_hold;

(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [1:0] request_sync;
reg request_seen;

always @(posedge clk_adc or negedge rst_n) begin
    if (!rst_n) begin
        request_sync       <= 2'b00;
        request_seen       <= 1'b0;
        state              <= ST_POWERUP_WAIT;
        powerup_count      <= 15'd0;
        init_bit_count     <= 6'd0;
        init_quiet2_count  <= 5'd0;
        init_cnv_high_count <= 2'd0;
        init_shift         <= INIT_CONFIG_WORD;
        quiet1_count       <= 6'd0;
        read_delay_count   <= 2'd0;
        bit_count          <= 5'd0;
        adc1_cnv           <= 1'b1;
        adc2_cnv           <= 1'b1;
        adc1_sck           <= 1'b0;
        adc2_sck           <= 1'b0;
        sdi1_reg           <= 1'b1;
        sdi2_reg           <= 1'b1;
        init_done          <= 1'b0;
        shift_reg1         <= 16'd0;
        shift_reg2         <= 16'd0;
        adc1_data_hold     <= 16'd0;
        adc2_data_hold     <= 16'd0;
        warmup_done        <= 1'b0;
        result_toggle      <= 1'b0;
        sample_period_dbg_meta <= 16'd25;
        sample_period_dbg  <= 16'd25;
    end else if (!adc_rst_n) begin
        request_sync       <= 2'b00;
        request_seen       <= 1'b0;
        state              <= ST_POWERUP_WAIT;
        powerup_count      <= 15'd0;
        init_bit_count     <= 6'd0;
        init_quiet2_count  <= 5'd0;
        init_cnv_high_count <= 2'd0;
        init_shift         <= INIT_CONFIG_WORD;
        quiet1_count       <= 6'd0;
        read_delay_count   <= 2'd0;
        bit_count          <= 5'd0;
        adc1_cnv           <= 1'b1;
        adc2_cnv           <= 1'b1;
        adc1_sck           <= 1'b0;
        adc2_sck           <= 1'b0;
        sdi1_reg           <= 1'b1;
        sdi2_reg           <= 1'b1;
        init_done          <= 1'b0;
        shift_reg1         <= 16'd0;
        shift_reg2         <= 16'd0;
        adc1_data_hold     <= 16'd0;
        adc2_data_hold     <= 16'd0;
        warmup_done        <= 1'b0;
        result_toggle      <= 1'b0;
        sample_period_dbg_meta <= 16'd25;
        sample_period_dbg  <= 16'd25;
    end else begin
        request_sync <= {request_sync[0], sample_req_toggle};
        // Bundled-data CDC for ILA diagnostics. sample_period_active stays
        // unchanged for an entire sample interval before request_sync reacts.
        sample_period_dbg_meta <= sample_period_active;
        sample_period_dbg      <= sample_period_dbg_meta;

        case (state)
            // Allow ADC supplies and reference to settle before configuration.
            ST_POWERUP_WAIT: begin
                adc1_cnv <= 1'b1;
                adc2_cnv <= 1'b1;
                adc1_sck <= 1'b0;
                adc2_sck <= 1'b0;
                sdi1_reg <= 1'b1;
                sdi2_reg <= 1'b1;
                if (powerup_count == POWERUP_WAIT - 1'b1) begin
                    powerup_count <= 15'd0;
                    state <= ST_INIT_START;
                end else begin
                    powerup_count <= powerup_count + 1'b1;
                end
            end

            // Start CS-mode register write. CNV falling selects register access.
            ST_INIT_START: begin
                adc1_cnv       <= 1'b0;
                adc2_cnv       <= 1'b0;
                sdi1_reg       <= INIT_CONFIG_WORD[15];
                sdi2_reg       <= INIT_CONFIG_WORD[15];
                init_shift     <= INIT_CONFIG_WORD;
                init_bit_count <= 6'd0;
                state          <= ST_INIT_WAIT;
            end

            // >=10 ns from CNV falling edge to first SCK rising edge.
            ST_INIT_WAIT: begin
                state <= ST_INIT_RISE;
            end

            // 100 MHz SCK: one 200 MHz clock high, one clock low.
            ST_INIT_RISE: begin
                adc1_sck <= 1'b1;
                adc2_sck <= 1'b1;
                state <= ST_INIT_FALL;
            end

            ST_INIT_FALL: begin
                adc1_sck <= 1'b0;
                adc2_sck <= 1'b0;
                if (init_bit_count == 6'd15) begin
                    // The final SCK falling edge ends the 16-bit register
                    // frame. Keep CNV low for >=70 ns before ending access.
                    init_quiet2_count <= 5'd0;
                    state <= ST_INIT_QUIET2;
                end else begin
                    init_bit_count <= init_bit_count + 1'b1;
                    init_shift <= {init_shift[14:0], 1'b0};
                    sdi1_reg <= init_shift[14];
                    sdi2_reg <= init_shift[14];
                    state <= ST_INIT_RISE;
                end
            end

            // clk_adc = 200 MHz (5 ns). Count 14 full clocks after the
            // final SCK falling edge, providing 70 ns tQUIET2 (>60 ns).
            ST_INIT_QUIET2: begin
                if (init_quiet2_count == 5'd13) begin
                    adc1_cnv <= 1'b1;
                    adc2_cnv <= 1'b1;
                    sdi1_reg <= 1'b1;
                    sdi2_reg <= 1'b1;
                    init_cnv_high_count <= 2'd0;
                    state <= ST_INIT_CNV_HIGH;
                end else begin
                    init_quiet2_count <= init_quiet2_count + 1'b1;
                end
            end

            // Keep CNV high for at least 10 ns to terminate register access
            // cleanly before returning to the normal conversion scheduler.
            ST_INIT_CNV_HIGH: begin
                if (init_cnv_high_count == 2'd1) begin
                    init_done <= 1'b1;
                    state <= ST_IDLE;
                end else begin
                    init_cnv_high_count <= init_cnv_high_count + 1'b1;
                end
            end

            ST_IDLE: begin
                adc1_cnv <= 1'b0;
                adc2_cnv <= 1'b0;
                adc1_sck <= 1'b0;
                adc2_sck <= 1'b0;
                sdi1_reg <= 1'b1;
                sdi2_reg <= 1'b1;
                if (request_sync[1] != request_seen) begin
                    request_seen      <= request_sync[1];
                    adc1_cnv          <= 1'b1;
                    adc2_cnv          <= 1'b1;
                    quiet1_count      <= 6'd0;
                    state             <= ST_QUIET1;
                end
            end

            // CS-mode Turbo: wait tQUIET1 >=190 ns after CNV rising,
            // then assert SDI low to read the previous conversion result.
            ST_QUIET1: begin
                if (quiet1_count == 6'd37) begin
                    sdi1_reg         <= 1'b0;
                    sdi2_reg         <= 1'b0;
                    read_delay_count <= 2'd0;
                    bit_count        <= 5'd0;
                    state            <= ST_READ_DELAY;
                end else begin
                    quiet1_count <= quiet1_count + 1'b1;
                end
            end

            // tEN >=10 ns. Wait two 200 MHz clocks before first SCK rising.
            ST_READ_DELAY: begin
                if (read_delay_count == 2'd1)
                    state <= ST_READ_RISE;
                else
                    read_delay_count <= read_delay_count + 1'b1;
            end

            ST_READ_RISE: begin
                adc1_sck <= 1'b1;
                adc2_sck <= 1'b1;
                // SDO is valid before the rising edge and advances after
                // the falling edge. Sampling here gives a half-SCK period of
                // margin; sampling in ST_READ_FALL races SDO transitions.
                if (bit_count == 5'd15) begin
                    if (warmup_done) begin
                        adc1_data_hold <= {shift_reg1[14:0], adc1_sdo};
                        adc2_data_hold <= {shift_reg2[14:0], adc2_sdo};
                        result_toggle  <= ~result_toggle;
                    end else begin
                        warmup_done <= 1'b1;
                    end
                end else begin
                    shift_reg1 <= {shift_reg1[14:0], adc1_sdo};
                    shift_reg2 <= {shift_reg2[14:0], adc2_sdo};
                end
                state <= ST_READ_FALL;
            end

            // SDO advances after this falling edge, so do not sample here.
            ST_READ_FALL: begin
                adc1_sck <= 1'b0;
                adc2_sck <= 1'b0;
                if (bit_count == 5'd15) begin
                    // Keep SDI low for one extra 200 MHz clock after the
                    // final SCK falling edge to satisfy SDO hold time.
                    state <= ST_READ_END;
                end else begin
                    bit_count  <= bit_count + 1'b1;
                    state      <= ST_READ_RISE;
                end
            end

            ST_READ_END: begin
                // SDI deasserts 5 ns after the final SCK falling edge.
                sdi1_reg <= 1'b1;
                sdi2_reg <= 1'b1;
                adc1_cnv <= 1'b0;
                adc2_cnv <= 1'b0;
                state <= ST_IDLE;
            end

            default: begin
                state     <= ST_POWERUP_WAIT;
                adc1_cnv  <= 1'b1;
                adc2_cnv  <= 1'b1;
                adc1_sck  <= 1'b0;
                adc2_sck  <= 1'b0;
                sdi1_reg  <= 1'b1;
                sdi2_reg  <= 1'b1;
                init_done <= 1'b0;
            end
        endcase
    end
end

// --------------------------------------------------------------------------
// Return completed sample data to 50 MHz domain.
// Data bus is held stable between result_toggle events.
// --------------------------------------------------------------------------
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [1:0] result_sync;
reg result_seen;

always @(posedge clk_sys or negedge rst_n) begin
    if (!rst_n) begin
        result_sync <= 2'b00;
        result_seen <= 1'b0;
        adc1_data   <= 16'd0;
        adc2_data   <= 16'd0;
        adc_valid   <= 1'b0;
    end else begin
        result_sync <= {result_sync[0], result_toggle};
        adc_valid   <= 1'b0;
        if (result_sync[1] != result_seen) begin
            result_seen <= result_sync[1];
            adc1_data   <= adc1_data_hold;
            adc2_data   <= adc2_data_hold;
            adc_valid   <= 1'b1;
        end
    end
end

endmodule
