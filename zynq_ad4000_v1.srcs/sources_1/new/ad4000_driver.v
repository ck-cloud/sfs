// ============================================================================
// File Name   : ad4000_driver.v
// Module Name : ad4000_driver
// Description : 双路独立 AD4000 采集驱动
//
//   两种工作模式，由 turbo_en 选择：
//
//   【legacy】turbo_en = 0 —— 3-wire 无 BUSY，SCK 25MHz，逐位读取
//       一次采样约 51 个 sys_clk 周期；sample_period 硬件下限 54
//       最高约 926 kS/s。IQ / MATCH 的 DSP 链按 400 kS/s 设计，用它。
//
//   【turbo 】turbo_en = 1 —— 3-wire TURBO，用于 2 MSPS 的 RAW 采集
//       上电用 SDI 写配置寄存器 (0x14 + 0x02) 使能 turbo (bit1)，
//       之后每帧转换与读数流水并行，t_CYC = sample_period 个 sys_clk 周期。
//       sample_period = 25 -> 500 ns -> 2.000 MSPS
//
//   ⚠ turbo 模式下 SDO 上读到的是【上一次】转换的结果（手册明确），
//     时间戳需回退一个 t_CYC，见 adc_packet_builder 侧补偿说明。
//
// 帧内时序（CNV↑ 为帧起点，单位 clk_fast 拍 = 5ns @200MHz）
// ---------------------------------------------------------------------------
//   c=0    CNV↑
//   c=40   CNV↓            t_QUIET1 = 200 ns  >= 190   ✓
//   c=46   首 SCK↑         CNV↓ 后 30 ns      >= 10    ✓ (t_EN/t_SCNVSCK)
//   c=47   bit0 采样       SCK↓+10 ns，窗口 [7.5, 11.5] ns  ✓
//   c=77   末 SCK↓
//   c=79   末采样
//   c=100  下次 CNV↑       t_QUIET2 = 115 ns  >= 60    ✓
//   SCK 周期 10 ns = 100 MHz >= 9.8 ns (仅 VIO > 2.7V 合法！)
//
// 用 tools/ad4000_timing_check.py 与 tools/ad4000_driver_model.py 可离线复核。
// ============================================================================

`timescale 1ns / 1ps

module ad4000_driver #(
    parameter integer CLK_HZ      = 50_000_000,  // sys_clk
    parameter integer FAST_HZ     = 200_000_000, // 高速时钟
    parameter integer TURBO_EN    = 1,           // 1 = turbo(2MSPS)，0 = legacy

    // ---- legacy 参数 ----
    // 旧版 52 拍时 SCK↓→CNV↑ 正好 60ns，踩在 t_QUIET2 下限上零余量，
    // 这里提到 54（80 ns）留出 PVT / 走线余量。
    parameter [15:0]  MIN_SAMPLE_PERIOD = 16'd54,

    // ---- turbo 帧内时序（clk_fast 周期，5ns/拍 @200MHz）----
    parameter integer C_CNV_FALL  = 40,    // 200 ns  >= t_QUIET1 190
    parameter integer C_SCK_START = 46,    // 230 ns，CNV↓ 后 30 ns
    parameter integer C_BITS      = 16,
    parameter integer C_BOOT      = 500_000, // 上电延时 2.5 ms
    parameter integer C_CFG_HOLD  = 40,      // 配置后保持 200 ns

    // ---- AD4000 配置寄存器 ----
    parameter [7:0]   CFG_COMMAND   = 8'h14, // 写配置寄存器（ADI 官方驱动定义）
    parameter [7:0]   CFG_TURBO_VAL = 8'h02  // bit1 = Turbo Mode Enable
) (
    input  wire        clk,           // sys_clk —— 对外接口与时间基准
    input  wire        rst_n,
    input  wire        clk_fast,      // 高速时钟，turbo 用（建议 200MHz）

    input  wire [15:0] sample_period, // sys_clk 周期数；turbo 时即 t_CYC
    input  wire        turbo_en,      // 1 = turbo mode

    // SDO 采样相位微调（每个 ADC 独立，上板用 ILA 扫描确定）
    input  wire [4:0]  sdo_delay_taps1,
    input  wire [4:0]  sdo_delay_taps2,

    output reg         adc1_cnv,
    output reg         adc1_sck,
    output reg         adc1_sdi,
    input  wire        adc1_sdo,

    output reg         adc2_cnv,
    output reg         adc2_sck,
    output reg         adc2_sdi,
    input  wire        adc2_sdo,

    output reg  [15:0] adc1_data,
    output reg  [15:0] adc2_data,
    output reg         adc_valid,

    output wire        cfg_done,
    output wire [3:0]  dbg_state
);

localparam integer TURBO_EN_INT = TURBO_EN;

// ============================================================================
// legacy：3-wire 无 BUSY，SCK 25MHz
// ============================================================================
localparam L_IDLE = 3'd0, L_CONVERT = 3'd1, L_READ_DATA = 3'd2, L_DONE = 3'd3;

reg [2:0]  l_state;
reg [7:0]  l_clk_cnt;
reg [4:0]  l_bit_cnt;
reg [15:0] l_shift_reg1, l_shift_reg2;

wire [15:0] l_eff_period =
    (sample_period >= MIN_SAMPLE_PERIOD) ? sample_period : MIN_SAMPLE_PERIOD;

reg  [15:0] l_sample_timer;
wire        l_time_to_sample = (l_sample_timer >= (l_eff_period - 16'd1));

reg        l_cnv1, l_cnv2, l_sck1, l_sck2, l_valid;
reg [15:0] l_data1, l_data2;

always @(posedge clk) begin
    if (!rst_n) l_sample_timer <= 16'd0;
    else if (l_time_to_sample) l_sample_timer <= 16'd0;
    else l_sample_timer <= l_sample_timer + 1'b1;
end

always @(posedge clk) begin
    if (!rst_n) begin
        l_state      <= L_IDLE;
        l_cnv1 <= 1'b0; l_cnv2 <= 1'b0;
        l_sck1 <= 1'b0; l_sck2 <= 1'b0;
        l_valid <= 1'b0;
        l_data1 <= 16'd0; l_data2 <= 16'd0;
        l_clk_cnt <= 8'd0; l_bit_cnt <= 5'd0;
        l_shift_reg1 <= 16'd0; l_shift_reg2 <= 16'd0;
    end else begin
        l_valid <= 1'b0;
        case (l_state)
            L_IDLE: begin
                l_sck1 <= 1'b0; l_sck2 <= 1'b0;
                if (l_time_to_sample) begin
                    l_cnv1 <= 1'b1; l_cnv2 <= 1'b1;
                    l_state <= L_CONVERT; l_clk_cnt <= 8'd0;
                end
            end
            L_CONVERT: begin
                if (l_clk_cnt == 8'd16) begin
                    l_cnv1 <= 1'b0; l_cnv2 <= 1'b0;
                    l_state <= L_READ_DATA;
                    l_clk_cnt <= 8'd0; l_bit_cnt <= 5'd15;
                end else l_clk_cnt <= l_clk_cnt + 1'b1;
            end
            L_READ_DATA: begin
                if (l_clk_cnt == 8'd0) begin
                    l_sck1 <= 1'b1; l_sck2 <= 1'b1;
                    l_shift_reg1 <= {l_shift_reg1[14:0], adc1_sdo};
                    l_shift_reg2 <= {l_shift_reg2[14:0], adc2_sdo};
                    l_clk_cnt <= 8'd1;
                end else begin
                    l_sck1 <= 1'b0; l_sck2 <= 1'b0;
                    l_clk_cnt <= 8'd0;
                    if (l_bit_cnt == 5'd0) l_state <= L_DONE;
                    else l_bit_cnt <= l_bit_cnt - 1'b1;
                end
            end
            L_DONE: begin
                l_data1 <= l_shift_reg1; l_data2 <= l_shift_reg2;
                l_valid <= 1'b1; l_state <= L_IDLE;
            end
            default: l_state <= L_IDLE;
        endcase
    end
end

// ============================================================================
// turbo：全部在 clk_fast 域，用【单一绝对帧计数器】定死时序
// ============================================================================
localparam T_BOOT = 4'd0, T_CFG = 4'd1, T_CHOLD = 4'd2, T_STEADY = 4'd3;

// sample_period 跨到 clk_fast（稳定后使用）
reg [15:0] sp_f1, sp_f2;
always @(posedge clk_fast) begin
    if (!rst_n) begin
        sp_f1 <= 16'd25;
        sp_f2 <= 16'd25;
    end else begin
        sp_f1 <= sample_period;
        sp_f2 <= sp_f1;
    end
end

// frame_cycles = sample_period * (FAST_HZ / CLK_HZ)
// 200MHz / 50MHz = 4；sample_period = 25 -> 100 拍 = 500 ns
localparam integer C_RATIO = FAST_HZ / CLK_HZ;
wire [15:0] frame_cycles = sp_f2 * C_RATIO[15:0];

localparam integer C_SCK_FALL_LAST = C_SCK_START + 2 * (C_BITS - 1) + 1;
localparam integer C_LAST_SAMPLE   = C_SCK_FALL_LAST + 2;

reg  [3:0]  t_state;
reg  [15:0] t_cnt;          // 帧内绝对计数（T_STEADY 每帧归零）
reg  [15:0] t_boot_cnt;
reg  [5:0]  t_cfg_cnt;
reg  [15:0] t_shift1, t_shift2;
reg         t_cnv1, t_cnv2, t_sck1, t_sck2, t_sdi1, t_sdi2;
reg  [15:0] t_data1, t_data2;
reg         t_valid;
reg         cfg_done_r;

localparam [15:0] CFG_WORD = {CFG_COMMAND, CFG_TURBO_VAL};

// ---- SDO 相位微调 ----
wire sdo1_delayed, sdo2_delayed;

ad4000_sdo_idelay u_sdo_idelay1 (
    .rst_n (rst_n), .clk (clk_fast),
    .sdo_in (adc1_sdo), .delay_taps (sdo_delay_taps1), .sdo_out (sdo1_delayed)
);
ad4000_sdo_idelay u_sdo_idelay2 (
    .rst_n (rst_n), .clk (clk_fast),
    .sdo_in (adc2_sdo), .delay_taps (sdo_delay_taps2), .sdo_out (sdo2_delayed)
);

// ---- 帧内波形组合逻辑（全部由 t_cnt 直接译码，无隐藏状态）----
wire in_frame = (t_state == T_STEADY) && (t_cnt < frame_cycles);

// CNV：c=0 拉高，c=C_CNV_FALL 拉低
wire n_cnv = in_frame && (t_cnt < C_CNV_FALL[15:0]);

// SCK：c ∈ [C_SCK_START, C_SCK_FALL_LAST] 之间按 5ns 翻转
//   偶数 c -> 高，奇数 c -> 低
//   first rise c=C_SCK_START(46)高, c=47 低(=bit0 的下降沿), ...,
//   c=77 低(=bit15 的下降沿)
wire sck_window = in_frame && (t_cnt >= C_SCK_START[15:0]) &&
                  (t_cnt <= C_SCK_FALL_LAST[15:0]);
wire n_sck = sck_window && (t_cnt[0] == 1'b0);

// 采样点：SCK 下降沿后 2 拍 = c ∈ {49, 51, ..., 79}（奇数，且 >= C_SCK_START+3）
wire n_sample_en = in_frame && (t_cnt[0] == 1'b1) &&
                   (t_cnt >= (C_SCK_START + 3)) &&
                   (t_cnt <= C_LAST_SAMPLE);

always @(posedge clk_fast) begin
    if (!rst_n) begin
        t_state    <= T_BOOT;
        t_cnt      <= 16'd0;
        t_boot_cnt <= 16'd0;
        t_cfg_cnt  <= 6'd0;
        t_shift1   <= 16'd0;  t_shift2 <= 16'd0;
        t_cnv1 <= 1'b0; t_cnv2 <= 1'b0;
        t_sck1 <= 1'b0; t_sck2 <= 1'b0;
        t_sdi1 <= 1'b1; t_sdi2 <= 1'b1;
        t_data1 <= 16'd0; t_data2 <= 16'd0;
        t_valid <= 1'b0;
        cfg_done_r <= 1'b0;
    end else begin
        t_valid <= 1'b0;

        case (t_state)
            // ---- 上电等待 ----
            T_BOOT: begin
                t_sdi1 <= 1'b1; t_sdi2 <= 1'b1;
                t_cnv1 <= 1'b0; t_cnv2 <= 1'b0;
                t_sck1 <= 1'b0; t_sck2 <= 1'b0;
                if (t_boot_cnt >= C_BOOT[15:0]) begin
                    t_boot_cnt <= 16'd0;
                    t_cfg_cnt  <= 6'd0;
                    t_state    <= T_CFG;
                end else t_boot_cnt <= t_boot_cnt + 1'b1;
            end

            // ---- 写配置寄存器：CNV 保持低，SDI 移出 16 bit，SCK 供时钟 ----
            //   手册："CNV must be brought low to access the
            //          configuration register contents"
            T_CFG: begin
                t_cnv1 <= 1'b0; t_cnv2 <= 1'b0;
                if (t_cfg_cnt < C_BITS[5:0]) begin
                    t_sdi1 <= CFG_WORD[C_BITS-1 - t_cfg_cnt[4:0]];
                    t_sdi2 <= CFG_WORD[C_BITS-1 - t_cfg_cnt[4:0]];
                    t_sck1 <= ~t_cfg_cnt[0];   // c0 高 -> 上升沿；c1 低 -> 下降沿
                    t_sck2 <= ~t_cfg_cnt[0];
                    t_cfg_cnt <= t_cfg_cnt + 1'b1;
                end else begin
                    t_sck1 <= 1'b0; t_sck2 <= 1'b0;
                    t_sdi1 <= 1'b1; t_sdi2 <= 1'b1;
                    t_cfg_cnt <= 6'd0;
                    t_state   <= T_CHOLD;
                end
            end

            // ---- 配置后保持，然后进入稳态采集 ----
            T_CHOLD: begin
                t_sdi1 <= 1'b1; t_sdi2 <= 1'b1;
                t_sck1 <= 1'b0; t_sck2 <= 1'b0;
                if (t_cnt >= C_CFG_HOLD[15:0]) begin
                    t_cnt      <= 16'd0;
                    cfg_done_r <= 1'b1;
                    t_state    <= T_STEADY;
                end else t_cnt <= t_cnt + 1'b1;
            end

            // ---- 稳态：t_cnt 每帧 0..frame_cycles-1 循环 ----
            T_STEADY: begin
                // SDI 在 CNV↑ 时必须为高（turbo 3-wire 要求）
                t_sdi1 <= 1'b1; t_sdi2 <= 1'b1;
                t_cnv1 <= n_cnv;   t_cnv2 <= n_cnv;
                t_sck1 <= n_sck;   t_sck2 <= n_sck;

                if (n_sample_en) begin
                    t_shift1 <= {t_shift1[14:0], sdo1_delayed};
                    t_shift2 <= {t_shift2[14:0], sdo2_delayed};
                end

                // 帧尾：输出本帧数据，并回到 c=0
                if (t_cnt >= (frame_cycles - 16'd1)) begin
                    t_cnt   <= 16'd0;
                    t_data1 <= t_shift1;
                    t_data2 <= t_shift2;
                    t_valid <= 1'b1;
                end else begin
                    t_cnt <= t_cnt + 1'b1;
                end
            end

            default: t_state <= T_BOOT;
        endcase
    end
end

// ============================================================================
// turbo 数据 -> sys_clk 域（toggle 握手）
// ============================================================================
reg t_valid_tog;
always @(posedge clk_fast) begin
    if (!rst_n)       t_valid_tog <= 1'b0;
    else if (t_valid) t_valid_tog <= ~t_valid_tog;
end

(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [2:0] tv_sync;
always @(posedge clk) begin
    if (!rst_n) tv_sync <= 3'b000;
    else        tv_sync <= {tv_sync[1:0], t_valid_tog};
end

wire tv_pulse = tv_sync[2] ^ tv_sync[1];

reg [15:0] s_data1, s_data2;
always @(posedge clk) begin
    if (tv_pulse) begin
        s_data1 <= t_data1;
        s_data2 <= t_data2;
    end
end

// ============================================================================
// 输出选择
// ============================================================================
wire use_turbo = turbo_en & (TURBO_EN_INT != 0);

always @(*) begin
    if (use_turbo) begin
        adc1_cnv  = t_cnv1;  adc1_sck = t_sck1;  adc1_sdi = t_sdi1;
        adc2_cnv  = t_cnv2;  adc2_sck = t_sck2;  adc2_sdi = t_sdi2;
        adc1_data = s_data1; adc2_data = s_data2;
        adc_valid = tv_pulse;
    end else begin
        adc1_cnv  = l_cnv1;  adc1_sck = l_sck1;  adc1_sdi = 1'b1;
        adc2_cnv  = l_cnv2;  adc2_sck = l_sck2;  adc2_sdi = 1'b1;
        adc1_data = l_data1; adc2_data = l_data2;
        adc_valid = l_valid;
    end
end

assign cfg_done  = cfg_done_r;
assign dbg_state = t_state;

endmodule


// ============================================================================
// ad4000_sdo_idelay —— SDO 采样相位微调
//   IDELAYE2 @200MHz refclk，78 ps/tap，31 tap 上限约 2.4 ns，
//   覆盖 PCB 走线与器件延迟造成的相位偏差。
//
// ⚠ IDELAYE2 属 HP bank。若 SDO 引脚在 HR bank，综合会报错，
//   改用文件末尾注释里的纯寄存器延时版本。
// ⚠ IDELAYCTRL 全器件共用一个；本工程 RGMII 接收路径已有
//   IDELAYCTRL_inst (refclk 200MHz)，同一 clock region 内自动复用。
// ============================================================================
module ad4000_sdo_idelay (
    input  wire       rst_n,
    input  wire       clk,
    input  wire       sdo_in,
    input  wire [4:0] delay_taps,
    output wire       sdo_out
);
    wire delayed;

    IDELAYE2 #(
        .IDELAY_TYPE      ("VAR_LOAD"),
        .IDELAY_VALUE     (0),
        .REFCLK_FREQUENCY (200.0),
        .HIGH_SPEED_MODE  (0),
        .SIGNAL_PATTERN   ("DATA"),
        .DELAY_SRC        ("IDATAIN"),
        .CINVCTRL_SEL     ("FALSE"),
        .PIPE_SEL         ("FALSE")
    ) u_idelay (
        .IDATAIN    (sdo_in),
        .DATAIN     (1'b0),
        .C          (clk),
        .CE         (1'b0),
        .INC        (1'b0),
        .LD         (cfg_ld),
        .LDPIPEEN   (1'b0),
        .REGRST     (1'b0),
        .CNTVALUEIN (delay_taps),
        .CNTVALUEOUT(),
        .DATAOUT    (delayed)
    );

    // 上电后 LD 拉高一拍，把 delay_taps 载入 CNTVALUEIN
    reg [1:0] ld_cnt;
    always @(posedge clk) begin
        if (!rst_n)             ld_cnt <= 2'd0;
        else if (ld_cnt < 2'd2) ld_cnt <= ld_cnt + 1'b1;
    end
    wire cfg_ld = (ld_cnt == 2'd0);

    assign sdo_out = delayed;
endmodule

// ============================================================================
// 备选：SDO 在 HR bank 时用纯寄存器延时（粒度 5 ns，靠调整采样拍号对齐）
//
// module ad4000_sdo_idelay (
//     input  wire       rst_n,
//     input  wire       clk,
//     input  wire       sdo_in,
//     input  wire [4:0] delay_taps,
//     output wire       sdo_out
// );
//     reg [3:0] pipe;
//     always @(posedge clk) begin
//         if (!rst_n) pipe <= 4'd0;
//         else        pipe <= {pipe[2:0], sdo_in};
//     end
//     reg d;
//     always @(*) begin
//         case (delay_taps[1:0])
//             2'd0: d = pipe[0];
//             2'd1: d = pipe[1];
//             2'd2: d = pipe[2];
//             default: d = pipe[3];
//         endcase
//     end
//     assign sdo_out = d;
// endmodule
// ============================================================================
