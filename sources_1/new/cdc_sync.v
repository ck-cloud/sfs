// ============================================================================
// File Name   : cdc_sync.v
// Module Name : cdc_sync
// Description : 通用双触发器 CDC 同步器
//
//   将单比特输入跨时钟域同步到输出，消除亚稳态。
//   用于 adc_start_en、data_mode、sonar_tx_enable、adc_run 等控制信号的跨域。
// ============================================================================

module cdc_sync (
    input  wire clk,
    input  wire rst_n,
    input  wire din,
    output wire dout
);

    // Mark the synchronizer flops so Vivado preserves the CDC chain.
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [1:0] sync;

    always @(posedge clk) begin
        if (!rst_n)
            sync <= 2'b00;
        else
            sync <= {sync[0], din};
    end

    assign dout = sync[1];

endmodule
