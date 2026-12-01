// ============================================================================
// File Name   : ad4000_driver.v
// Module Name : ad4000_driver
// Description : 双路独立 AD4000 采集驱动, 适配 50MHz 系统时钟
//
// 时序 : CNV 拉高启动转换 -> 16 周期转换等待 -> CNV 拉低
//        -> SCK 上升沿采样 SDO 16bit -> 输出 adc1/adc2_data 与 adc_valid
//
// 采样率 : 由 sample_period 配置 (单位 = sys_clk 周期数)
//          例 : 50MHz / 125 = 400 kS/s
//          状态机完成一次采样约需 51 个周期, 周期小于 52 时按 52 处理
//          (实际可达上限约 50MHz/52 = 961 kS/s)
// ============================================================================

module ad4000_driver(
    input              clk,           // 50MHz 系统时钟
    input              rst_n,         // 低电平复位

    // 采样周期配置 (sys_clk 域, 准静态, 由上层寄存后接入)
    input      [15:0]  sample_period, // 采样周期 = N 个 sys_clk 周期 (N >= 52)

    // ADC 1 物理接口 (独立)
    output reg         adc1_cnv,      // ADC1 转换触发/片选信号
    output reg         adc1_sck,      // ADC1 SPI 时钟 (25MHz)
    output wire        adc1_sdi,      // ADC1 模式配置 (固定接高电平)
    input              adc1_sdo,      // ADC1 SPI 数据输入
    
    // ADC 2 物理接口 (独立)
    output reg         adc2_cnv,      // ADC2 转换触发/片选信号
    output reg         adc2_sck,      // ADC2 SPI 时钟 (25MHz)
    output wire        adc2_sdi,      // ADC2 模式配置 (固定接高电平)
    input              adc2_sdo,      // ADC2 SPI 数据输入
    
    // 用户逻辑数据接口
    output reg [15:0]  adc1_data,     // ADC1 16-bit 完整采样数据
    output reg [15:0]  adc2_data,     // ADC2 16-bit 完整采样数据
    output reg         adc_valid      // 数据有效单脉冲信号 (两路同步)
);

// SDI 配置为高电平，使能 3线/4线 CS 模式 (无BUSY指示)
assign adc1_sdi = 1'b1;
assign adc2_sdi = 1'b1;

// 状态机定义
localparam IDLE      = 3'd0;
localparam CONVERT   = 3'd1;
localparam READ_DATA = 3'd2;
localparam DONE      = 3'd3;

reg [2:0]  state;
reg [7:0]  clk_cnt;       
reg [4:0]  bit_cnt;       
reg [15:0] shift_reg1; 
reg [15:0] shift_reg2;    

// ============================================================================
// 采样率控制
//
// sample_period 为自由运行定时器的周期 (sys_clk 周期数)。
// 状态机完成一次转换+读数约需 51 个周期, 若 period < 52,
// 定时脉冲会在状态机忙碌期间被错过 (实际采样率减半且抖动),
// 因此硬件下限钳位到 52 -> 最高约 961 kS/s。
// ============================================================================

localparam [15:0] MIN_SAMPLE_PERIOD = 16'd52;

wire [15:0] eff_sample_period =
    (sample_period >= MIN_SAMPLE_PERIOD) ?
    sample_period : MIN_SAMPLE_PERIOD;

reg [15:0] sample_timer;

wire time_to_sample =
    (sample_timer >= (eff_sample_period - 16'd1));

always @(posedge clk) begin
    if (!rst_n) begin
        sample_timer <= 16'd0;
    end else begin
        if (time_to_sample)
            sample_timer <= 16'd0;
        else
            sample_timer <= sample_timer + 1'b1;
    end
end

// 主状态机
always @(posedge clk) begin
    if (!rst_n) begin
        state      <= IDLE;
        adc1_cnv   <= 1'b0;
        adc2_cnv   <= 1'b0;
        adc1_sck   <= 1'b0;
        adc2_sck   <= 1'b0;
        adc_valid  <= 1'b0;
        adc1_data  <= 16'd0;
        adc2_data  <= 16'd0;
        clk_cnt    <= 8'd0;
        bit_cnt    <= 5'd0;
        shift_reg1 <= 16'd0;
        shift_reg2 <= 16'd0;
    end else begin
        adc_valid <= 1'b0; 
        
        case (state)
            IDLE: begin
                adc1_sck <= 1'b0;
                adc2_sck <= 1'b0;
                if (time_to_sample) begin
                    adc1_cnv <= 1'b1;         // 同时拉高两路的 CNV 启动转换
                    adc2_cnv <= 1'b1;
                    state    <= CONVERT;
                    clk_cnt  <= 8'd0;
                end
            end
            
            CONVERT: begin
                // AD4000 转换时间约 320ns，在 50MHz 下等待 16 个周期
                if (clk_cnt == 8'd16) begin 
                    adc1_cnv <= 1'b0;         // 转换结束，拉低 CNV
                    adc2_cnv <= 1'b0;         // 此时 AD4000 会立刻吐出最高位 D15
                    state    <= READ_DATA;
                    clk_cnt  <= 8'd0;
                    bit_cnt  <= 5'd15;        // 准备读取 16 位数据
                end else begin
                    clk_cnt <= clk_cnt + 1'b1;
                end
            end
            
            READ_DATA: begin
                // 在 SCK 上升沿采样数据，在下降沿切换时钟
                if (clk_cnt == 8'd0) begin
                    adc1_sck <= 1'b1;
                    adc2_sck <= 1'b1;
                    // AD4000 输出数据为 MSB 先出，左移操作完美契合
                    shift_reg1 <= {shift_reg1[14:0], adc1_sdo};
                    shift_reg2 <= {shift_reg2[14:0], adc2_sdo};
                    clk_cnt <= 8'd1;
                end else begin
                    adc1_sck <= 1'b0; 
                    adc2_sck <= 1'b0; 
                    clk_cnt <= 8'd0;
                    
                    if (bit_cnt == 5'd0) begin
                        state <= DONE;
                    end else begin
                        bit_cnt <= bit_cnt - 1'b1;
                    end
                end
            end
            
            DONE: begin
                adc1_data <= shift_reg1;
                adc2_data <= shift_reg2;
                adc_valid <= 1'b1;           // 产生数据有效脉冲
                state     <= IDLE;
            end
            
            default: state <= IDLE;
        endcase
    end
end
endmodule