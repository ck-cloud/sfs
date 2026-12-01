`timescale 1ns / 1ps

module tb_sonar_rx_timing;

    reg clk;
    reg rst_n;

    reg tx_start_pulse;
    reg adc_valid;

    wire [31:0] tx_sequence;
    wire [31:0] rx_sample_cnt;
    wire sample_index_valid;


    // ========================================================================
    // DUT
    // ========================================================================

    sonar_rx_timing dut (
        .clk                (clk),
        .rst_n              (rst_n),

        .tx_start_pulse     (tx_start_pulse),
        .adc_valid          (adc_valid),

        .tx_sequence        (tx_sequence),
        .rx_sample_cnt      (rx_sample_cnt),
        .sample_index_valid (sample_index_valid)
    );


    // ========================================================================
    // 50 MHz clock
    // ========================================================================

    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end


    // ========================================================================
    // ADC valid
    //
    // 400 kSPS
    // period = 2.5 us
    //
    // Produce one 20 ns pulse every 2.5 us.
    // ========================================================================

    initial begin
        adc_valid = 1'b0;

        wait(rst_n);

        forever begin
            #2480;
            adc_valid = 1'b1;

            #20;
            adc_valid = 1'b0;
        end
    end


    // ========================================================================
    // TX start
    //
    // PRT = 20 ms
    // ========================================================================

    initial begin
        rst_n          = 1'b0;
        tx_start_pulse = 1'b0;

        #1000;
        rst_n = 1'b1;

        #1000;

        forever begin
            tx_start_pulse = 1'b1;

            #20;
            tx_start_pulse = 1'b0;

            #19999980;
        end
    end


    // ========================================================================
    // Monitor
    // ========================================================================

    always @(posedge clk) begin
        if (tx_start_pulse) begin
            $display(
                "TX start: time=%0t, old sample count=%0d, sequence=%0d",
                $time,
                rx_sample_cnt,
                tx_sequence
            );
        end
    end


    // ========================================================================
    // End
    // ========================================================================

    initial begin
        #45000000;
        $finish;
    end

endmodule