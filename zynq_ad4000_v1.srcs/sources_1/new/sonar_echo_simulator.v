// ============================================================================
// File Name   : sonar_echo_simulator.v
// Description : 声纳回波仿真器，用延迟线模拟固定距离目标的回波
//               DELAY_SAMPLES 决定延迟(距离)，ECHO_AMPLITUDE 决定幅度
// ============================================================================

`timescale 1ns / 1ps

module sonar_echo_simulator #(
    parameter integer DELAY_SAMPLES  = 800,
    parameter integer ECHO_AMPLITUDE = 8000
)(
    input  wire        clk,
    input  wire        rst_n,

    // 400 kS/s ADC timing pulse
    input  wire        adc_valid,

    // FPGA TX waveform
    input  wire        tx_active,
    input  wire        tx_carrier,

    // Simulated unsigned 16-bit ADC output
    output reg [15:0]   sim_adc_data
);

    // ========================================================================
    // Delay line
    //
    // One entry per ADC sample:
    //
    // bit[1] = TX active
    // bit[0] = TX carrier
    //
    // Fs_ADC = 400 kS/s
    //
    // DELAY_SAMPLES = 800:
    //
    // delay = 800 / 400000
    //       = 2 ms
    //
    // water range:
    //
    // R = c * delay / 2
    //   = 1500 * 0.002 / 2
    //   = 1.5 m
    // ========================================================================

    reg [1:0] delay_mem [0:DELAY_SAMPLES-1];

    reg [15:0] wr_ptr;

    reg delayed_active;
    reg delayed_carrier;

    integer k;


    // ========================================================================
    // Delay / ADC Simulation
    // ========================================================================

    always @(posedge clk) begin

        if (!rst_n) begin

            wr_ptr <= 16'd0;

            delayed_active  <= 1'b0;
            delayed_carrier <= 1'b0;

            sim_adc_data <= 16'd32768;

            for (k = 0; k < DELAY_SAMPLES; k = k + 1)
                delay_mem[k] <= 2'b00;

        end
        else if (adc_valid) begin

            // Read delayed TX sample.
            delayed_active <= delay_mem[wr_ptr][1];

            delayed_carrier <= delay_mem[wr_ptr][0];


            // Store current TX state.
            delay_mem[wr_ptr] <= {
                tx_active,
                tx_carrier
            };


            // Circular address.
            if (wr_ptr == DELAY_SAMPLES - 1)
                wr_ptr <= 16'd0;
            else
                wr_ptr <= wr_ptr + 1'b1;


            // ------------------------------------------------------------
            // Simulated unsigned ADC
            //
            // ADC midscale:
            //     32768
            //
            // Echo:
            //     +/- ECHO_AMPLITUDE
            // ------------------------------------------------------------

            if (delayed_active) begin

                if (delayed_carrier)
                    sim_adc_data <=
                        16'd32768 + ECHO_AMPLITUDE;

                else
                    sim_adc_data <=
                        16'd32768 - ECHO_AMPLITUDE;

            end
            else begin

                sim_adc_data <= 16'd32768;

            end

        end

    end

endmodule