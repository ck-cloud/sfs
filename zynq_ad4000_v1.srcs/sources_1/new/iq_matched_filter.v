// ============================================================================
// File Name   : iq_matched_filter.v
// Description : 复匹配滤波器 (100 tap)，对 100 kS/s IQ 基带做相干积累
//               系数来自 lfm_mf_i_rom / lfm_mf_q_rom (Q1.15)，2 拍 ROM 延迟
// ============================================================================

`timescale 1ns / 1ps

module iq_matched_filter #(
    parameter integer TAPS = 100
)
(
    input  wire                 clk,
    input  wire                 rst_n,

    // 100 kS/s complex IQ
    input  wire signed [17:0]   i_in,
    input  wire signed [17:0]   q_in,
    input  wire                 in_valid,

    // Full precision matched-filter output
    output reg  signed [43:0]   match_i,
    output reg  signed [43:0]   match_q,
    output reg                  match_valid,

    // Debug
    output wire                 busy,
    output wire [6:0]           debug_tap,

    output wire signed [15:0] debug_coeff_i,
    output wire signed [15:0] debug_coeff_q,
    output wire signed [17:0] debug_sample_i,
    output wire signed [17:0] debug_sample_q,
    output wire signed [34:0] debug_tap_real,
    output wire signed [34:0] debug_tap_imag
);


    // ====================================================================
    // Input history
    //
    // Circular buffer:
    //
    // wr_ptr       = newest input sample position
    //
    // tap 0:
    //     x[n]
    //
    // tap 1:
    //     x[n-1]
    //
    // ...
    //
    // tap 99:
    //     x[n-99]
    // ====================================================================

    reg signed [17:0] i_mem [0:TAPS-1];
    reg signed [17:0] q_mem [0:TAPS-1];

    reg [6:0] wr_ptr;

    reg signed [17:0] newest_i;
    reg signed [17:0] newest_q;


    // ====================================================================
    // Coefficient ROM
    //
    // ROM:
    //     16 bit
    //     100 depth
    //     2 clock read latency
    // ====================================================================

    reg  [6:0]  coeff_addr;

    wire [15:0] coeff_i_raw;
    wire [15:0] coeff_q_raw;

    wire signed [15:0] coeff_i;
    wire signed [15:0] coeff_q;

    assign coeff_i = $signed(coeff_i_raw);
    assign coeff_q = $signed(coeff_q_raw);


    lfm_mf_i_rom u_lfm_mf_i_rom (
        .clka  (clk),
        .addra (coeff_addr),
        .douta (coeff_i_raw)
    );


    lfm_mf_q_rom u_lfm_mf_q_rom (
        .clka  (clk),
        .addra (coeff_addr),
        .douta (coeff_q_raw)
    );


    // ====================================================================
    // State Machine
    // ====================================================================

    localparam ST_IDLE  = 3'd0;
    localparam ST_ROM1  = 3'd1;
    localparam ST_ROM2  = 3'd2;
    localparam ST_READ  = 3'd3;
    localparam ST_MAC   = 3'd4;
    localparam ST_DONE  = 3'd5;

    reg [2:0] state;

    reg [6:0] tap_cnt;


    assign busy =
        (state != ST_IDLE);

    assign debug_tap =
        tap_cnt;


    // ====================================================================
    // Current history sample
    // ====================================================================

    reg signed [17:0] sample_i;
    reg signed [17:0] sample_q;

    reg [6:0] history_addr;


    // ====================================================================
    // Accumulator
    //
    // 18-bit sample × 16-bit Q1.15 coefficient
    // = 34-bit product
    //
    // 100 tap accumulation:
    // use 44 bits for comfortable margin.
    // ====================================================================

    reg signed [43:0] acc_i;
    reg signed [43:0] acc_q;


    // ====================================================================
    // Products
    // ====================================================================

    wire signed [33:0] prod_ii;
    wire signed [33:0] prod_qq;
    wire signed [33:0] prod_iq;
    wire signed [33:0] prod_qi;


   
    

    assign prod_ii =
        sample_i * coeff_i;

    assign prod_qq =
        sample_q * coeff_q;

    assign prod_iq =
        sample_i * coeff_q;

    assign prod_qi =
        sample_q * coeff_i;


    // ====================================================================
    // Complex tap result
    //
    // (I + jQ)(hI + jhQ)
    //
    // Real:
    //     I*hI - Q*hQ
    //
    // Imag:
    //     I*hQ + Q*hI
    // ====================================================================

    wire signed [34:0] tap_real;
    wire signed [34:0] tap_imag;


    assign debug_coeff_i = coeff_i;
    assign debug_coeff_q = coeff_q;

    assign debug_sample_i = sample_i;
    assign debug_sample_q = sample_q;

    assign debug_tap_real = tap_real;
    assign debug_tap_imag = tap_imag;

    
    assign tap_real =
        $signed(prod_ii) -
        $signed(prod_qq);

    assign tap_imag =
        $signed(prod_iq) +
        $signed(prod_qi);


    // ====================================================================
    // History address calculation
    // ====================================================================

    integer hist_temp;

    always @(*) begin

        hist_temp =
            wr_ptr - tap_cnt;

        if (hist_temp < 0)
            hist_temp =
                hist_temp + TAPS;

        history_addr =
            hist_temp[6:0];

    end


    // ====================================================================
    // Main FSM
    // ====================================================================

    integer k;

    always @(posedge clk) begin

        if (!rst_n) begin

            wr_ptr      <= 7'd0;

            newest_i    <= 18'sd0;
            newest_q    <= 18'sd0;

            coeff_addr  <= 7'd0;

            tap_cnt     <= 7'd0;

            sample_i    <= 18'sd0;
            sample_q    <= 18'sd0;

            acc_i       <= 44'sd0;
            acc_q       <= 44'sd0;

            match_i     <= 44'sd0;
            match_q     <= 44'sd0;

            match_valid <= 1'b0;

            state       <= ST_IDLE;


            for (k = 0; k < TAPS; k = k + 1) begin

                i_mem[k] <= 18'sd0;
                q_mem[k] <= 18'sd0;

            end

        end
        else begin

            match_valid <= 1'b0;


            case (state)

                // =========================================================
                // Wait for new 100 kS/s IQ sample
                // =========================================================

                ST_IDLE:
                begin

                    if (in_valid) begin

                        // Store newest sample
                        i_mem[wr_ptr] <= i_in;
                        q_mem[wr_ptr] <= q_in;

                        newest_i <= i_in;
                        newest_q <= q_in;


                        // Start coefficient 0
                        tap_cnt    <= 7'd0;
                        coeff_addr <= 7'd0;

                        acc_i <= 44'sd0;
                        acc_q <= 44'sd0;


                        // ROM latency = 2
                        state <= ST_ROM1;

                    end

                end


                // =========================================================
                // ROM latency cycle 1
                // =========================================================

                ST_ROM1:
                begin

                    state <= ST_ROM2;

                end


                // =========================================================
                // ROM latency cycle 2
                // =========================================================

                ST_ROM2:
                begin

                    state <= ST_READ;

                end


                // =========================================================
                // Read sample corresponding to current tap
                // =========================================================

                ST_READ:
                begin

                    // tap 0 must use the newly latched input
                    if (tap_cnt == 0) begin

                        sample_i <= newest_i;
                        sample_q <= newest_q;

                    end
                    else begin

                        sample_i <= i_mem[history_addr];
                        sample_q <= q_mem[history_addr];

                    end


                    state <= ST_MAC;

                end


                // =========================================================
                // Complex MAC
                // =========================================================

                ST_MAC:
                begin

                    if (tap_cnt == TAPS-1) begin

                        // Include final tap in output
                        match_i <=
                            acc_i +
                            tap_real;

                        match_q <=
                            acc_q +
                            tap_imag;

                        match_valid <= 1'b1;

                        state <= ST_DONE;

                    end
                    else begin

                        acc_i <=
                            acc_i +
                            tap_real;

                        acc_q <=
                            acc_q +
                            tap_imag;


                        tap_cnt <=
                            tap_cnt + 1'b1;

                        coeff_addr <=
                            tap_cnt + 1'b1;


                        // New ROM address requires another
                        // two clock latency cycles.
                        state <= ST_ROM1;

                    end

                end


                // =========================================================
                // Advance circular buffer
                // =========================================================

                ST_DONE:
                begin

                    if (wr_ptr == TAPS-1)
                        wr_ptr <= 7'd0;
                    else
                        wr_ptr <= wr_ptr + 1'b1;

                    state <= ST_IDLE;

                end


                default:
                begin

                    state <= ST_IDLE;

                end

            endcase

        end

    end


endmodule