// ============================================================================
// File Name   : udp_tx_scheduler.v
// Description : UDP 发送调度器
//               按 FIFO 水位在 ARP / ICMP / UDP 三类报文之间仲裁发送权
// ============================================================================

module udp_tx_scheduler #(
    parameter [15:0] COOLDOWN_CYCLES = 16'd12500
) (
    input  wire       gmii_tx_clk,
    input  wire       gmii_rx_clk,
    input  wire       rst_n,

    input  wire       adc_run_tx,      // ADC 运行 (已同步到 tx 域)

    // 当前模式所需完整包长
    input  wire [15:0] packet_bytes,

    // FIFO 水位
    input  wire [11:0] rd_data_count,

    // UDP 状态
    input  wire       udp_tx_done,

    // ARP / ICMP 状态 (rx 域)
    input  wire       arp_tx_en,
    input  wire       arp_tx_done,
    input  wire       icmp_tx_start_en,
    input  wire       icmp_tx_done,

    // 输出
    output reg        tx_start_en
);

    // ====================================================================
    // RX 域 : ARP / ICMP active 检测
    // ====================================================================

    reg arp_active_rx;
    reg icmp_active_rx;

    always @(posedge gmii_rx_clk) begin
        if (!rst_n)
            arp_active_rx <= 1'b0;
        else if (arp_tx_en)
            arp_active_rx <= 1'b1;
        else if (arp_tx_done)
            arp_active_rx <= 1'b0;
    end

    always @(posedge gmii_rx_clk) begin
        if (!rst_n)
            icmp_active_rx <= 1'b0;
        else if (icmp_tx_start_en)
            icmp_active_rx <= 1'b1;
        else if (icmp_tx_done)
            icmp_active_rx <= 1'b0;
    end

    // ====================================================================
    // RX -> TX 域同步 (双触发器)
    // ====================================================================

    reg arp_busy;
    reg arp_busy_r;
    reg icmp_busy;
    reg icmp_busy_r;

    always @(posedge gmii_tx_clk) begin
        if (!rst_n) begin
            arp_busy   <= 1'b0;
            arp_busy_r <= 1'b0;
            icmp_busy   <= 1'b0;
            icmp_busy_r <= 1'b0;
        end
        else begin
            arp_busy   <= arp_busy_r;
            arp_busy_r <= arp_active_rx;

            icmp_busy   <= icmp_busy_r;
            icmp_busy_r <= icmp_active_rx;
        end
    end

    // ====================================================================
    // TX 域 : 发送调度
    // ====================================================================

    reg [15:0] cooldown_cnt;
    reg        is_sending;

    always @(posedge gmii_tx_clk) begin
        if (!rst_n || !adc_run_tx) begin
            cooldown_cnt <= 16'd0;
            tx_start_en  <= 1'b0;
            is_sending   <= 1'b0;
        end
        else begin
            // 冷却计数递减
            if (cooldown_cnt != 16'd0)
                cooldown_cnt <= cooldown_cnt - 1'b1;

            // 发送状态跟踪
            if (tx_start_en)
                is_sending <= 1'b1;
            else if (udp_tx_done) begin
                is_sending   <= 1'b0;
                cooldown_cnt <= COOLDOWN_CYCLES;
            end

            // 满一个包就触发发送
            if (rd_data_count >= packet_bytes &&
                !tx_start_en &&
                !is_sending &&
                (cooldown_cnt == 16'd0) &&
                !icmp_busy &&
                !arp_busy)
                tx_start_en <= 1'b1;
            else
                tx_start_en <= 1'b0;
        end
    end

endmodule
