// ============================================================================
// File Name   : udp_tx_cfg_parser.v
// Description : 发射波形参数 UDP 配置解析
//
//   命令格式（6 字节，一包一条）：
//     5A 5A 05 ID HH LL
//
//   ID 表
//     0x00  FCW_START[15:0]   起始频率 FCW 低 16 位（只写影子）
//     0x01  FCW_START[31:16]  起始频率 FCW 高 16 位（写影子并提交整组）
//     0x02  FCW_STOP[15:0]
//     0x03  FCW_STOP[31:16]   （提交）
//     0x04  STEP_Q8[15:0]
//     0x05  STEP_Q8[31:16]    （提交）
//     0x06  PULSE_US          脉宽（us，提交）
//     0x07  PRT_US            重复周期（us，提交）
//     0x08  DEAD_CLK          死区（sys_clk 周期数，提交）
//     0x0F  COMMIT            把影子寄存器一次性提交到输出
//
//   32-bit 字段请先写下半（00/02/04）再写上半（01/03/05），上半会提交，
//   避免半套 FCW/STEP 被发射链路采走。改完全部参数后再发 0x0F 也可以。
//
//   解析在 pkt_done 的下一拍进行，保证与 rec_en 同拍的最后一字节已写入 b5。
//   提交后下一拍翻转 cfg_tog，供 sys_clk 域做握手采样。
//
//   FCW = f / CLK_HZ * 2^32，由上位机按实际频率算好下发。
// ============================================================================

module udp_tx_cfg_parser (
    input  wire        clk,             // gmii_rx_clk
    input  wire        rst_n,

    input  wire        rx_en,
    input  wire [7:0]  rx_data,
    input  wire        rx_pkt_done,
    input  wire [15:0] rx_byte_num,

    output reg  [31:0] cfg_fcw_start,
    output reg  [31:0] cfg_fcw_stop,
    output reg  [31:0] cfg_step_q8,
    output reg  [15:0] cfg_pulse_us,
    output reg  [15:0] cfg_prt_us,
    output reg  [15:0] cfg_dead_clk,

    output reg         cfg_tog
);

    localparam [31:0] DEF_FCW_START = 32'd11166915;
    localparam [31:0] DEF_FCW_STOP  = 32'd14602889;
    localparam [31:0] DEF_STEP_Q8   = 32'd17592;

    reg [2:0]  byte_cnt;
    reg [7:0]  b0, b1, b2, b3, b4, b5;

    reg        parse_pending;
    reg [15:0] byte_num_hold;
    reg        tog_pending;

    reg [31:0] sh_fcw_start;
    reg [31:0] sh_fcw_stop;
    reg [31:0] sh_step_q8;
    reg [15:0] sh_pulse_us;
    reg [15:0] sh_prt_us;
    reg [15:0] sh_dead_clk;

    always @(posedge clk) begin
        if (!rst_n) begin
            byte_cnt       <= 3'd0;
            b0             <= 8'd0;
            b1             <= 8'd0;
            b2             <= 8'd0;
            b3             <= 8'd0;
            b4             <= 8'd0;
            b5             <= 8'd0;
            parse_pending  <= 1'b0;
            byte_num_hold  <= 16'd0;
            tog_pending    <= 1'b0;

            sh_fcw_start   <= DEF_FCW_START;
            sh_fcw_stop    <= DEF_FCW_STOP;
            sh_step_q8     <= DEF_STEP_Q8;
            sh_pulse_us    <= 16'd1000;
            sh_prt_us      <= 16'd20000;
            sh_dead_clk    <= 16'd10;

            cfg_fcw_start  <= DEF_FCW_START;
            cfg_fcw_stop   <= DEF_FCW_STOP;
            cfg_step_q8    <= DEF_STEP_Q8;
            cfg_pulse_us   <= 16'd1000;
            cfg_prt_us     <= 16'd20000;
            cfg_dead_clk   <= 16'd10;
            cfg_tog        <= 1'b0;
        end
        else begin
            tog_pending <= 1'b0;

            if (tog_pending)
                cfg_tog <= ~cfg_tog;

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

            // 先解析上一包（b5 已在上一拍写入），再响应本拍 pkt_done
            if (parse_pending) begin
                parse_pending <= 1'b0;

                if ((byte_num_hold >= 16'd6) &&
                    (b0 == 8'h5A) && (b1 == 8'h5A) && (b2 == 8'h05)) begin

                    case (b3)
                        8'h00: sh_fcw_start[15:0]  <= {b4, b5};
                        8'h01: begin
                            sh_fcw_start[31:16]    <= {b4, b5};
                            cfg_fcw_start          <= {{b4, b5}, sh_fcw_start[15:0]};
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        8'h02: sh_fcw_stop[15:0]   <= {b4, b5};
                        8'h03: begin
                            sh_fcw_stop[31:16]     <= {b4, b5};
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= {{b4, b5}, sh_fcw_stop[15:0]};
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        8'h04: sh_step_q8[15:0]    <= {b4, b5};
                        8'h05: begin
                            sh_step_q8[31:16]      <= {b4, b5};
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= {{b4, b5}, sh_step_q8[15:0]};
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        8'h06: begin
                            sh_pulse_us            <= {b4, b5};
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= {b4, b5};
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        8'h07: begin
                            sh_prt_us              <= {b4, b5};
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= {b4, b5};
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        8'h08: begin
                            sh_dead_clk            <= {b4, b5};
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= {b4, b5};
                            tog_pending            <= 1'b1;
                        end
                        8'h0F: begin
                            cfg_fcw_start          <= sh_fcw_start;
                            cfg_fcw_stop           <= sh_fcw_stop;
                            cfg_step_q8            <= sh_step_q8;
                            cfg_pulse_us           <= sh_pulse_us;
                            cfg_prt_us             <= sh_prt_us;
                            cfg_dead_clk           <= sh_dead_clk;
                            tog_pending            <= 1'b1;
                        end
                        default: ;
                    endcase
                end
            end

            // pkt_done 与最后一拍 rec_en 对齐：本拍只锁存 b5，下一拍再解析
            if (rx_pkt_done) begin
                byte_cnt      <= 3'd0;
                parse_pending <= 1'b1;
                byte_num_hold <= rx_byte_num;
            end
        end
    end

endmodule
