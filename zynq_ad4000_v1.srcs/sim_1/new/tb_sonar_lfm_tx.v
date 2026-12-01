`timescale 1ns / 1ps

module tb_sonar_lfm_tx;

    reg clk = 0;
    reg rst_n = 0;
    reg tx_enable = 0;

    wire tx_p;
    wire tx_n;
    wire tx_active;
    wire tx_start_pulse;
    wire carrier_raw;
    wire [31:0] debug_phase;
    wire [31:0] debug_fcw;

    sonar_lfm_tx dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .tx_enable      (tx_enable),

        .cfg_fcw_start  (32'd11166915),
        .cfg_fcw_stop   (32'd14602889),
        .cfg_step_q8    (32'd17592),
        .cfg_pulse_us   (16'd1000),
        .cfg_prt_us     (16'd20000),
        .cfg_dead_clk   (16'd10),

        .tx_p           (tx_p),
        .tx_n           (tx_n),

        .tx_active      (tx_active),
        .tx_start_pulse (tx_start_pulse),

        .carrier_raw    (carrier_raw),
        .debug_phase    (debug_phase),
        .debug_fcw      (debug_fcw)
    );

    // 50 MHz
    always #10 clk = ~clk;


    initial begin
        #1000;
        rst_n = 1;

        #1000;
        tx_enable = 1;

        // Run 22 ms
        #22000000;

        $finish;
    end


    // Safety check
    always @(posedge clk) begin
        if (tx_p && tx_n) begin
            $display("ERROR: tx_p && tx_n");
            $stop;
        end
    end

endmodule