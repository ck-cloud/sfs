// ============================================================================
// File Name   : ad5270_driver.v
// Description : AD5270 数字电位器 SPI 驱动
//               先发解锁字(1C02)，间隔后写入 RDAC 阻值码，含 t7 保持时间
// ============================================================================

`timescale 1ns / 1ps

module ad5270_driver #(
    parameter integer CLK_HZ  = 50_000_000,     // 系统时钟
    parameter integer SPI_HZ   = 1_000_000,      // SPI时钟
    parameter integer T7_HOLD_CYCLES = 10,       // 最后一个下降沿后保持时间
    parameter integer GAP_CYCLES     = 50,       // 两帧之间的SYNC高电平间隔
    parameter [15:0] CTRL_UNLOCK_WORD = 16'h1C02 // 先解锁RDAC更新
)(
    input  wire       clk,
    input  wire       rst_n,

    input  wire       set_req,      // 1拍脉冲
    input  wire [9:0] res_val,      // RDAC码值

    output reg        set_done,     // 完成脉冲

    output reg        spi_sync_n,   // SYNC# / CS，低有效
    output reg        spi_sclk,     // SCLK，空闲低
    output reg        spi_mosi      // DIN
);

    //=====================================================
    // 分频
    //=====================================================
    localparam integer HALF_DIV_RAW = CLK_HZ / (2 * SPI_HZ);
    localparam integer HALF_DIV     = (HALF_DIV_RAW < 1) ? 1 : HALF_DIV_RAW;

    //=====================================================
    // 状态机
    //=====================================================
    localparam [2:0] S_IDLE            = 3'd0;
    localparam [2:0] S_SEND_UNLOCK     = 3'd1;
    localparam [2:0] S_HOLD_UNLOCK     = 3'd2;  // t7
    localparam [2:0] S_GAP             = 3'd3;  // 两帧间隔
    localparam [2:0] S_SEND_RDAC       = 3'd4;
    localparam [2:0] S_HOLD_RDAC       = 3'd5;  // t7
    localparam [2:0] S_DONE            = 3'd6;

    reg [2:0]  state;
    reg [15:0] tx_word;
    reg [4:0]  bit_idx;
    reg [31:0] div_cnt;
    reg [15:0] hold_cnt;
    reg [15:0] gap_cnt;
    reg        phase;             // 0: 低半周准备上升沿, 1: 高半周准备下降沿
    reg        start_d;
    reg        frame_done_pending;

    wire [15:0] rdac_word = {2'b00, 4'b0001, res_val}; // 00 + CMD1 + D[9:0]

    //=====================================================
    // 主逻辑
    //=====================================================
    always @(posedge clk) begin
        if (!rst_n) begin
            state              <= S_IDLE;
            spi_sync_n         <= 1'b1;
            spi_sclk           <= 1'b0;
            spi_mosi           <= 1'b0;
            set_done           <= 1'b0;
            tx_word            <= 16'd0;
            bit_idx            <= 5'd0;
            div_cnt            <= 32'd0;
            hold_cnt           <= 16'd0;
            gap_cnt            <= 16'd0;
            phase              <= 1'b0;
            start_d            <= 1'b0;
            frame_done_pending <= 1'b0;
        end
        else begin
            start_d  <= set_req;
            set_done <= 1'b0;

            case (state)
                //=================================================
                // 空闲：等 set_req 上升沿
                //=================================================
                S_IDLE: begin
                    spi_sync_n <= 1'b1;
                    spi_sclk   <= 1'b0;
                    spi_mosi   <= 1'b0;

                    if (set_req && !start_d) begin
                        tx_word            <= CTRL_UNLOCK_WORD;
                        bit_idx            <= 5'd15;
                        div_cnt            <= HALF_DIV - 1;
                        hold_cnt           <= T7_HOLD_CYCLES[15:0];
                        phase              <= 1'b0;
                        frame_done_pending <= 1'b0;
                        spi_sync_n         <= 1'b0;
                        spi_sclk           <= 1'b0;
                        state              <= S_SEND_UNLOCK;
                    end
                end

                //=================================================
                // 第一帧：解锁字 16'h1C02
                // 规则：上升沿更新数据，下降沿采样数据
                //=================================================
                S_SEND_UNLOCK: begin
                    spi_sync_n <= 1'b0;

                    if (div_cnt != 0) begin
                        div_cnt <= div_cnt - 1'b1;
                    end
                    else begin
                        div_cnt <= HALF_DIV - 1;

                        if (phase == 1'b0) begin
                            // 上升沿：更新/推出当前位
                            spi_sclk <= 1'b1;
                            spi_mosi <= tx_word[bit_idx];

                            if (bit_idx == 0)
                                frame_done_pending <= 1'b1;
                            else
                                bit_idx <= bit_idx - 1'b1;

                            phase <= 1'b1;
                        end
                        else begin
                            // 下降沿：AD5270采样当前MOSI
                            spi_sclk <= 1'b0;

                            if (frame_done_pending) begin
                                frame_done_pending <= 1'b0;
                                hold_cnt <= T7_HOLD_CYCLES[15:0];
                                state    <= S_HOLD_UNLOCK;
                            end
                            else begin
                                phase <= 1'b0;
                            end
                        end
                    end
                end

                //=================================================
                // 第一帧结束后的 t7 保持
                //=================================================
                S_HOLD_UNLOCK: begin
                    spi_sync_n <= 1'b0;
                    spi_sclk   <= 1'b0;
                    // spi_mosi 保持不变

                    if (hold_cnt != 0) begin
                        hold_cnt <= hold_cnt - 1'b1;
                    end
                    else begin
                        spi_sync_n <= 1'b1;          // 拉高SYNC，帧结束
                        gap_cnt    <= GAP_CYCLES[15:0];
                        state      <= S_GAP;
                    end
                end

                //=================================================
                // 两帧之间间隔
                //=================================================
                S_GAP: begin
                    spi_sync_n <= 1'b1;
                    spi_sclk   <= 1'b0;

                    if (gap_cnt != 0) begin
                        gap_cnt <= gap_cnt - 1'b1;
                    end
                    else begin
                        tx_word            <= rdac_word;
                        bit_idx            <= 5'd15;
                        div_cnt            <= HALF_DIV - 1;
                        hold_cnt           <= T7_HOLD_CYCLES[15:0];
                        phase              <= 1'b0;
                        frame_done_pending <= 1'b0;
                        spi_sync_n         <= 1'b0;
                        spi_sclk           <= 1'b0;
                        state              <= S_SEND_RDAC;
                    end
                end

                //=================================================
                // 第二帧：RDAC写入
                //=================================================
                S_SEND_RDAC: begin
                    spi_sync_n <= 1'b0;

                    if (div_cnt != 0) begin
                        div_cnt <= div_cnt - 1'b1;
                    end
                    else begin
                        div_cnt <= HALF_DIV - 1;

                        if (phase == 1'b0) begin
                            // 上升沿：更新/推出当前位
                            spi_sclk <= 1'b1;
                            spi_mosi <= tx_word[bit_idx];

                            if (bit_idx == 0)
                                frame_done_pending <= 1'b1;
                            else
                                bit_idx <= bit_idx - 1'b1;

                            phase <= 1'b1;
                        end
                        else begin
                            // 下降沿：采样
                            spi_sclk <= 1'b0;

                            if (frame_done_pending) begin
                                frame_done_pending <= 1'b0;
                                hold_cnt <= T7_HOLD_CYCLES[15:0];
                                state    <= S_HOLD_RDAC;
                            end
                            else begin
                                phase <= 1'b0;
                            end
                        end
                    end
                end

                //=================================================
                // 第二帧结束后的 t7 保持
                //=================================================
                S_HOLD_RDAC: begin
                    spi_sync_n <= 1'b0;
                    spi_sclk   <= 1'b0;
                    // spi_mosi 保持不变

                    if (hold_cnt != 0) begin
                        hold_cnt <= hold_cnt - 1'b1;
                    end
                    else begin
                        spi_sync_n <= 1'b1;
                        state      <= S_DONE;
                    end
                end

                //=================================================
                // 完成脉冲
                //=================================================
                S_DONE: begin
                    spi_sync_n <= 1'b1;
                    spi_sclk   <= 1'b0;
                    set_done   <= 1'b1;
                    state      <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

endmodule