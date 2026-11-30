// ============================================================================
// File Name   : udp_ad5270_cfg_parser.v
// Description : AD5270 UDP 配置解析
//               5A 5A 02 01 HH LL : 手动阻值码（10 bit）
//               5A 5A 02 02 MM 00 : 模式切换（0 = MANUAL，1 = TVG）
// ============================================================================

module udp_ad5270_cfg_parser (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        rx_en,
    input  wire [7:0]  rx_data,
    input  wire        rx_pkt_done,
    input  wire [15:0] rx_byte_num,

    output reg         cfg_valid,
    output reg [9:0]   cfg_res_val,

    output reg         mode_valid,
    output reg         ad5270_mode
);

    reg [2:0] byte_cnt;

    reg [7:0] b0;
    reg [7:0] b1;
    reg [7:0] b2;
    reg [7:0] b3;
    reg [7:0] b4;
    reg [7:0] b5;

    // =========================================================================
    // 主逻辑
    // =========================================================================
    always @(posedge clk) begin
        if (!rst_n) begin
            byte_cnt    <= 3'd0;

            b0          <= 8'd0;
            b1          <= 8'd0;
            b2          <= 8'd0;
            b3          <= 8'd0;
            b4          <= 8'd0;
            b5          <= 8'd0;

            cfg_valid   <= 1'b0;
            cfg_res_val <= 10'd0;

            mode_valid  <= 1'b0;
            ad5270_mode <= 1'b1;   // 默认 TVG 模式
        end
        else begin
            // 默认脉冲拉低
            cfg_valid  <= 1'b0;
            mode_valid <= 1'b0;

            // -------------------------------------------------------------
            // 接收期间缓存前 6 个字节
            // -------------------------------------------------------------
            if (rx_en) begin
                case (byte_cnt)
                    3'd0: b0 <= rx_data;
                    3'd1: b1 <= rx_data;
                    3'd2: b2 <= rx_data;
                    3'd3: b3 <= rx_data;
                    3'd4: b4 <= rx_data;
                    3'd5: b5 <= rx_data;
                    default: ;
                endcase

                if (byte_cnt != 3'd7)
                    byte_cnt <= byte_cnt + 3'd1;
            end

            // -------------------------------------------------------------
            // 包结束时解析命令
            // -------------------------------------------------------------
            if (rx_pkt_done) begin
                byte_cnt <= 3'd0;

                if (rx_byte_num >= 16'd6) begin

                    // -----------------------------------------------------
                    // 5A 5A 02 01 HH LL -> AD5270 Code
                    // -----------------------------------------------------
                    if ((b0 == 8'h5A) &&
                        (b1 == 8'h5A) &&
                        (b2 == 8'h02) &&
                        (b3 == 8'h01)) begin

                        cfg_res_val <= {b4[1:0], b5};
                        cfg_valid   <= 1'b1;
                    end

                    // -----------------------------------------------------
                    // 5A 5A 02 02 MM 00 -> Mode select
                    //   MM = 0 -> MANUAL
                    //   MM = 1 -> TVG
                    // -----------------------------------------------------
                    else if ((b0 == 8'h5A) &&
                             (b1 == 8'h5A) &&
                             (b2 == 8'h02) &&
                             (b3 == 8'h02)) begin

                        ad5270_mode <= b4[0];
                        mode_valid   <= 1'b1;
                    end
                end
            end
        end
    end

endmodule
