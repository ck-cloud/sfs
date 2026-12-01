// ============================================================================
// File Name   : sonar_rx_timing.v
// Description : 声纳接收时序基准，建立 TX 与 ADC 采样的统一时间参考
//
// 输出 :
//   tx_sequence         每次发射脉冲累加一次的发射序号
//   rx_sample_cnt       自最近一次 TX 起的相对 ADC 采样计数
//   absolute_sample_cnt 全局 ADC 采样绝对计数（TX 不复位）
//   tx_absolute_sample  最近一次 TX 发生时的绝对采样位置
// ============================================================================

`timescale 1ns / 1ps

module sonar_rx_timing (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        tx_start_pulse,
    input  wire        adc_valid,

    // Debug
    output reg  [31:0] tx_sequence,
    output reg  [31:0] rx_sample_cnt,

    // Absolute ADC sample time
    output reg  [31:0] absolute_sample_cnt,

    // Absolute ADC sample value at latest TX_START
    output reg  [31:0] tx_absolute_sample
);

    always @(posedge clk) begin
        if (!rst_n) begin
            tx_sequence         <= 32'd0;
            rx_sample_cnt       <= 32'd0;
            absolute_sample_cnt <= 32'd0;
            tx_absolute_sample  <= 32'd0;
        end
        else begin

            // ------------------------------------------------
            // Absolute ADC time never resets on TX.
            // ------------------------------------------------

            if (adc_valid)
                absolute_sample_cnt <= absolute_sample_cnt + 1'b1;

            // ------------------------------------------------
            // TX timing
            // ------------------------------------------------

            if (tx_start_pulse) begin
                tx_sequence <= tx_sequence + 1'b1;

                // Save current absolute ADC sample position.
                tx_absolute_sample <= absolute_sample_cnt;

                // New relative RX frame.
                rx_sample_cnt <= 32'd0;
            end
            else if (adc_valid) begin
                rx_sample_cnt <= rx_sample_cnt + 1'b1;
            end

        end
    end

endmodule
