// ============================================================================
// File Name   : sonar_lfm_tx.v
// Description : 声纳 LFM（线性调频）发射，DDS 扫频 + 死区互补差分输出
//
//   频率 : f_start -> f_stop 线性扫频，由 FCW 直接给定（Q32 相位累加器）
//   时序 : cfg_pulse_us 脉宽 / cfg_prt_us 重复周期 / cfg_dead_clk 死区
//   输出 : tx_p / tx_n 互补差分，切换前插入可配置死区
//
// 两个关键修正（相对旧版）
//   1) 脉宽结束对齐到载波过零点，不再硬切 —— 旧版在 frame_cnt 到点后立刻把
//      tx_p/tx_n 清零，若当时正处于某个半周期中间，最后半个周期被截断，
//      示波器上表现为"脉冲尾部缺一块 / 占空比突变"。
//   2) 起始电平由相位直接驱动 —— 旧版用"边沿检测 + target_side"决定输出，
//      而相位从 0 开始时第一个半周没有边沿事件，tx_n 不会拉高，
//      表现为"脉冲头部有一段两路全低"。
//
// 参数全部可在运行时通过 UDP 命令 5A 5A 05 ID HH LL 配置，详见
// udp_tx_cfg_parser.v。tx_active = 0（停发或 ping 间隙）时跟随配置，
// 脉冲进行中锁存，因此可在发射开启时改参数，下一 ping 生效。
// ============================================================================

module sonar_lfm_tx (
    input  wire        clk,             // 50 MHz sys_clk
    input  wire        rst_n,
    input  wire        tx_enable,

    // ------------------------------------------------------------------
    // 运行时配置（准静态，sys_clk 域）
    // ------------------------------------------------------------------
    input  wire [31:0] cfg_fcw_start,   // f_start * 2^32 / CLK_HZ
    input  wire [31:0] cfg_fcw_stop,    // f_stop  * 2^32 / CLK_HZ
    input  wire [31:0] cfg_step_q8,     // 每 clk 的 FCW 增量，Q8（低 8 位为小数）
    input  wire [15:0] cfg_pulse_us,    // 脉宽，单位 us
    input  wire [15:0] cfg_prt_us,      // 脉冲重复周期，单位 us
    input  wire [15:0] cfg_dead_clk,    // 死区，单位 sys_clk 周期（1 clk = 20 ns）

    // ------------------------------------------------------------------
    // 差分输出
    // ------------------------------------------------------------------
    output reg         tx_p,
    output reg         tx_n,

    // ------------------------------------------------------------------
    // 时序标志
    // ------------------------------------------------------------------
    output reg         tx_active,
    output reg         tx_start_pulse,

    output wire        carrier_raw,
    output wire [31:0] debug_phase,
    output wire [31:0] debug_fcw,
    output wire [1:0]  debug_side
);

    localparam integer CLK_MHZ = 50;

    // ========================================================================
    // 配置锁存
    //   复位或 tx_active = 0 : 跟随外部配置（含 ping 间隙）
    //   tx_active = 1        : 锁存，当前这一 ping 参数不变
    //   下一 ping 开始前 DDS 预装 fcw 时已经是新值
    // ========================================================================

    reg [31:0] fcw_start_r;
    reg [31:0] fcw_stop_r;
    reg [31:0] step_q8_r;
    reg [15:0] pulse_us_r;
    reg [15:0] prt_us_r;
    reg [15:0] dead_clk_r;

    always @(posedge clk) begin
        if (!rst_n || !tx_active) begin
            fcw_start_r <= cfg_fcw_start;
            fcw_stop_r  <= cfg_fcw_stop;
            step_q8_r   <= cfg_step_q8;
            pulse_us_r  <= cfg_pulse_us;
            prt_us_r    <= cfg_prt_us;
            dead_clk_r  <= cfg_dead_clk;
        end
    end

    // ========================================================================
    // 派生参数
    // ========================================================================

    // us -> sys_clk 周期数
    wire [31:0] pulse_cycles = {16'd0, pulse_us_r} * CLK_MHZ;
    wire [31:0] prt_cycles   = {16'd0, prt_us_r}   * CLK_MHZ;

    // 死区上限 255 clk（5.1 us），避免配置错误把整个半周期吃掉
    wire [7:0]  dead_clk  = (dead_clk_r > 16'd255) ? 8'd255 : dead_clk_r[7:0];
    wire [7:0]  dead_last = (dead_clk == 8'd0) ? 8'd0 : (dead_clk - 8'd1);

    // PRT 至少要能容纳脉宽，否则钳位到 脉宽 + 64 clk
    wire [31:0] prt_eff =
        (prt_cycles > pulse_cycles + 32'd64) ? prt_cycles : (pulse_cycles + 32'd64);

    // 终止 FCW 必须大于起始，否则退化为恒频
    wire [31:0] fcw_stop_eff =
        (fcw_stop_r > fcw_start_r) ? fcw_stop_r : fcw_start_r;

    // ========================================================================
    // 相位累加器（Q32 DDS）
    //   步进用 Q8 表示：整数部分走 fcw，小数部分由 frac_acc 累加进位，
    //   等效分辨率 1/256 FCW，扫频斜率的量化误差可以忽略。
    // ========================================================================

    reg [31:0] phase_acc;
    reg [31:0] fcw;
    reg [7:0]  frac_acc;

    wire [23:0] step_int = step_q8_r[31:8];
    wire [7:0]  step_fra = step_q8_r[7:0];

    wire [8:0]  frac_sum = {1'b0, step_fra} + {1'b0, frac_acc};
    wire [31:0] fcw_inc  = {8'd0, step_int} + {31'd0, frac_sum[8]};
    wire [31:0] fcw_next = fcw + fcw_inc;

    // 相位 MSB 变化 = 载波过零点（0 / pi）
    reg phase_msb_d;

    always @(posedge clk) begin
        if (!rst_n)
            phase_msb_d <= 1'b0;
        else
            phase_msb_d <= phase_acc[31];
    end

    wire phase_edge = (phase_acc[31] != phase_msb_d);

    // ========================================================================
    // 帧定时
    // ========================================================================

    reg [31:0] frame_cnt;

    // 到达理论脉宽后，等载波过零点再结束，保证输出完整半周期
    wire pulse_timeout = (frame_cnt >= pulse_cycles);

    wire pulse_end_tick =
        (pulse_timeout && phase_edge) ||
        (frame_cnt >= prt_eff - 32'd2);

    always @(posedge clk) begin
        if (!rst_n || !tx_enable) begin
            frame_cnt      <= 32'd0;
            tx_active      <= 1'b0;
            tx_start_pulse <= 1'b0;
        end
        else begin
            tx_start_pulse <= 1'b0;

            if (frame_cnt >= prt_eff - 32'd1)
                frame_cnt <= 32'd0;
            else
                frame_cnt <= frame_cnt + 32'd1;

            if (frame_cnt == 32'd0) begin
                tx_active      <= 1'b1;
                tx_start_pulse <= 1'b1;
            end
            else if (pulse_end_tick) begin
                tx_active <= 1'b0;
            end
        end
    end

    // ========================================================================
    // DDS 累加
    // ========================================================================

    always @(posedge clk) begin
        if (!rst_n) begin
            phase_acc <= 32'd0;
            fcw       <= 32'd0;
            frac_acc  <= 8'd0;
        end
        else if (!tx_enable || !tx_active) begin
            // 每个 ping 从零相位重新开始，保证各 ping 相位一致
            phase_acc <= 32'd0;
            fcw       <= fcw_start_r;
            frac_acc  <= 8'd0;
        end
        else begin
            phase_acc <= phase_acc + fcw;
            frac_acc  <= frac_sum[7:0];

            if (fcw_next < fcw_stop_eff)
                fcw <= fcw_next;
            else
                fcw <= fcw_stop_eff;
        end
    end

    // 载波只由相位决定，门控交给输出级
    assign carrier_raw = phase_acc[31];

    // ========================================================================
    // 互补输出 + 死区
    //
    //   S_OFF : 两路全低
    //   S_P   : tx_p = 1
    //   S_N   : tx_n = 1
    //
    //   目标电平由 (tx_active, 载波相位) 直接给出，任何切换都先回 S_OFF
    //   并停留 dead_clk 个周期。这样起始的第一个半周也能正常输出。
    // ========================================================================

    localparam [1:0] S_OFF = 2'd0;
    localparam [1:0] S_P   = 2'd1;
    localparam [1:0] S_N   = 2'd2;

    reg [1:0] cur;
    reg [1:0] want;
    reg [7:0] dead_cnt;

    always @(posedge clk) begin
        if (!rst_n) begin
            cur      <= S_OFF;
            want     <= S_OFF;
            dead_cnt <= 8'd0;
            tx_p     <= 1'b0;
            tx_n     <= 1'b0;
        end
        else begin
            if (!tx_active)
                want <= S_OFF;
            else if (carrier_raw)
                want <= S_P;
            else
                want <= S_N;

            if (cur == want) begin
                dead_cnt <= 8'd0;
            end
            else if (cur != S_OFF) begin
                // 需要换向：先两路全低
                tx_p     <= 1'b0;
                tx_n     <= 1'b0;
                cur      <= S_OFF;
                dead_cnt <= 8'd0;
            end
            else begin
                // 已在全低状态，倒计时后建立目标电平
                if (dead_cnt >= dead_last) begin
                    cur      <= want;
                    tx_p     <= (want == S_P);
                    tx_n     <= (want == S_N);
                    dead_cnt <= 8'd0;
                end
                else begin
                    dead_cnt <= dead_cnt + 8'd1;
                end
            end
        end
    end

    // ========================================================================
    // Debug
    // ========================================================================

    assign debug_phase = phase_acc;
    assign debug_fcw   = fcw;
    assign debug_side  = cur;

endmodule
