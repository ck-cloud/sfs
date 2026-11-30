// ============================================================================
// File Name   : adc_packet_builder.v
// Description : ADC 数据打包器
//               RAW   : 5A5A + 序号 + 首采样绝对位置 + TX 绝对位置 + 256 组 ADC1/ADC2
//               IQ    : 5A51 + 序号 + 首采样绝对位置 + TX 绝对位置 + 254 组 I/Q
//               MATCH : 5A52 + 序号 + 首采样绝对位置 + TX 绝对位置 + 254 组匹配结果
// ============================================================================

module adc_packet_builder (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 adc_start_en,

    input  wire [1:0]           data_mode,

    // ------------------------------------------------------------------------
    // RAW
    // ------------------------------------------------------------------------
    input  wire [15:0]          adc1_data,
    input  wire [15:0]          adc2_data,
    input  wire                 adc_valid,

    // ------------------------------------------------------------------------
    // IQ
    // ------------------------------------------------------------------------
    input  wire signed [17:0]   i_baseband,
    input  wire signed [17:0]   q_baseband,
    input  wire                 iq_valid,

    // ------------------------------------------------------------------------
    // MATCH
    // ------------------------------------------------------------------------
    input  wire signed [15:0]   match_i,
    input  wire signed [15:0]   match_q,
    input  wire                 match_valid,

    // ------------------------------------------------------------------------
    // Sonar timing
    // ------------------------------------------------------------------------
    input  wire [31:0]          absolute_sample_cnt,
    input  wire [31:0]          tx_absolute_sample,

    // ------------------------------------------------------------------------
    // FIFO
    // ------------------------------------------------------------------------
    output reg  [31:0]          fifo_din,
    output reg                  fifo_wr_en
);

    localparam MODE_RAW   = 2'd0;
    localparam MODE_IQ    = 2'd1;
    localparam MODE_MATCH = 2'd2;

    // ====================================================================
    // Packet counter
    // ====================================================================

    reg [15:0] packet_cnt;
    reg [1:0]  data_mode_d;

    wire mode_changed;
    assign mode_changed = (data_mode != data_mode_d);

    // ====================================================================
    // RAW packet state
    //
    // Word 0 : 5A5A + packet_cnt
    // Word 1 : first_absolute_sample
    // Word 2 : tx_absolute_sample
    // Word 3 : first raw data
    // Word 4~259 : remaining 255 raw data words
    // ====================================================================

    reg [1:0]  raw_header_state;
    reg [8:0]  raw_sample_cnt;

    reg [31:0] raw_first_data;
    reg [31:0] raw_first_abs_sample;
    reg [31:0] raw_tx_abs_sample;

    // ====================================================================
    // Complex packet state (IQ / MATCH)
    //
    // Word 0 : header + packet_cnt
    // Word 1 : first_absolute_sample
    // Word 2 : tx_absolute_sample
    // Word 3 : first complex data
    // Word 4~256 : remaining 253 complex data words
    // ====================================================================

    reg [1:0]  complex_header_state;
    reg [8:0]  complex_sample_cnt;

    reg [31:0] complex_first_data;
    reg [31:0] complex_first_abs_sample;
    reg [31:0] complex_tx_abs_sample;

    // ====================================================================
    // IQ 18 -> signed 16 saturation
    // ====================================================================

    function [15:0] sat18_to16;
        input signed [17:0] x;
        begin
            if (x > 18'sd32767)
                sat18_to16 = 16'h7FFF;
            else if (x < -18'sd32768)
                sat18_to16 = 16'h8000;
            else
                sat18_to16 = x[15:0];
        end
    endfunction

    wire [15:0] i16;
    wire [15:0] q16;

    assign i16 = sat18_to16(i_baseband);
    assign q16 = sat18_to16(q_baseband);

    // ====================================================================
    // Data words
    // ====================================================================

    wire [31:0] raw_data;
    wire [31:0] iq_data;
    wire [31:0] match_data;

    assign raw_data   = {adc1_data, adc2_data};
    assign iq_data    = {i16, q16};
    assign match_data = {match_i, match_q};

    // ====================================================================
    // Selected complex source
    // ====================================================================

    wire        complex_valid;
    wire [31:0] complex_data;
    wire [15:0] complex_header;

    assign complex_valid =
        (data_mode == MODE_MATCH) ? match_valid : iq_valid;

    assign complex_data =
        (data_mode == MODE_MATCH) ? match_data : iq_data;

    assign complex_header =
        (data_mode == MODE_MATCH) ? 16'h5A52 : 16'h5A51;

    // ====================================================================
    // Main FSM
    // ====================================================================

    always @(posedge clk) begin
        if (!rst_n) begin
            packet_cnt <= 16'd0;
            data_mode_d <= MODE_RAW;

            raw_header_state     <= 2'd0;
            raw_sample_cnt       <= 9'd0;
            raw_first_data       <= 32'd0;
            raw_first_abs_sample <= 32'd0;
            raw_tx_abs_sample    <= 32'd0;

            complex_header_state     <= 2'd0;
            complex_sample_cnt       <= 9'd0;
            complex_first_data       <= 32'd0;
            complex_first_abs_sample <= 32'd0;
            complex_tx_abs_sample    <= 32'd0;

            fifo_din   <= 32'd0;
            fifo_wr_en <= 1'b0;
        end
        else begin
            fifo_wr_en <= 1'b0;
            data_mode_d <= data_mode;

            // ------------------------------------------------------------
            // Stop / mode change
            // ------------------------------------------------------------
            if (!adc_start_en || mode_changed) begin
                raw_header_state   <= 2'd0;
                raw_sample_cnt     <= 9'd0;

                complex_header_state <= 2'd0;
                complex_sample_cnt   <= 9'd0;
            end

            // ------------------------------------------------------------
            // RAW mode
            // ------------------------------------------------------------
            else if (data_mode == MODE_RAW) begin

                // --------------------------------------------------------
                // Header extension words
                // --------------------------------------------------------
                if (raw_header_state == 2'd1) begin
                    fifo_din   <= raw_first_abs_sample;
                    fifo_wr_en <= 1'b1;
                    raw_header_state <= 2'd2;
                end
                else if (raw_header_state == 2'd2) begin
                    fifo_din   <= raw_tx_abs_sample;
                    fifo_wr_en <= 1'b1;
                    raw_header_state <= 2'd3;
                end
                else if (raw_header_state == 2'd3) begin
                    fifo_din   <= raw_first_data;
                    fifo_wr_en <= 1'b1;

                    raw_header_state <= 2'd0;
                    raw_sample_cnt   <= 9'd1;
                end

                // --------------------------------------------------------
                // New packet / normal raw samples
                // --------------------------------------------------------
                else if (adc_valid) begin

                    if (raw_sample_cnt == 9'd0) begin
                        // First sample of this packet
                        raw_first_data       <= raw_data;
                        raw_first_abs_sample <= absolute_sample_cnt;
                        raw_tx_abs_sample    <= tx_absolute_sample;

                        fifo_din <= {16'h5A5A, packet_cnt};
                        fifo_wr_en <= 1'b1;

                        packet_cnt <= packet_cnt + 16'd1;
                        raw_header_state <= 2'd1;
                    end
                    else begin
                        fifo_din   <= raw_data;
                        fifo_wr_en <= 1'b1;

                        if (raw_sample_cnt == 9'd255)
                            raw_sample_cnt <= 9'd0;
                        else
                            raw_sample_cnt <= raw_sample_cnt + 9'd1;
                    end
                end
            end

            // ------------------------------------------------------------
            // IQ / MATCH mode
            // ------------------------------------------------------------
            else begin

                // --------------------------------------------------------
                // Header extension words
                // --------------------------------------------------------
                if (complex_header_state == 2'd1) begin
                    fifo_din   <= complex_first_abs_sample;
                    fifo_wr_en <= 1'b1;
                    complex_header_state <= 2'd2;
                end
                else if (complex_header_state == 2'd2) begin
                    fifo_din   <= complex_tx_abs_sample;
                    fifo_wr_en <= 1'b1;
                    complex_header_state <= 2'd3;
                end
                else if (complex_header_state == 2'd3) begin
                    fifo_din   <= complex_first_data;
                    fifo_wr_en <= 1'b1;

                    complex_header_state <= 2'd0;
                    complex_sample_cnt   <= 9'd1;
                end

                // --------------------------------------------------------
                // New packet / normal complex samples
                // --------------------------------------------------------
                else if (complex_valid) begin

                    if (complex_sample_cnt == 9'd0) begin
                        // First complex sample of this packet
                        complex_first_data       <= complex_data;
                        complex_first_abs_sample <= absolute_sample_cnt;
                        complex_tx_abs_sample    <= tx_absolute_sample;

                        fifo_din <= {complex_header, packet_cnt};
                        fifo_wr_en <= 1'b1;

                        packet_cnt <= packet_cnt + 16'd1;
                        complex_header_state <= 2'd1;
                    end
                    else begin
                        fifo_din   <= complex_data;
                        fifo_wr_en <= 1'b1;

                        if (complex_sample_cnt == 9'd253)
                            complex_sample_cnt <= 9'd0;
                        else
                            complex_sample_cnt <= complex_sample_cnt + 9'd1;
                    end
                end
            end
        end
    end

endmodule
