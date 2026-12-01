

`timescale 1ns / 1ps

module eth_udp_loop (
    input           sys_clk,
    input           sys_rst_n,

    // ========================================================================
    // Zynq PS DDR & FIXED_IO (专用硬核引脚，无需写 XDC 约束)
    // ========================================================================
    inout [14:0]    DDR_addr,
    inout [2:0]     DDR_ba,
    inout           DDR_cas_n,
    inout           DDR_ck_n,
    inout           DDR_ck_p,
    inout           DDR_cke,
    inout           DDR_cs_n,
    inout [3:0]     DDR_dm,
    inout [31:0]    DDR_dq,
    inout [3:0]     DDR_dqs_n,
    inout [3:0]     DDR_dqs_p,
    inout           DDR_odt,
    inout           DDR_ras_n,
    inout           DDR_reset_n,
    inout           DDR_we_n,
    inout           FIXED_IO_ddr_vrn,
    inout           FIXED_IO_ddr_vrp,
    inout [53:0]    FIXED_IO_mio,
    inout           FIXED_IO_ps_clk,
    inout           FIXED_IO_ps_porb,
    inout           FIXED_IO_ps_srstb,

    // ========================================================================
    // ADC1
    // ========================================================================
    output          adc1_cnv,
    output          adc1_sck,
    output          adc1_sdi,
    input           adc1_sdo,

    // ========================================================================
    // ADC2
    // ========================================================================
    output          adc2_cnv,
    output          adc2_sck,
    output          adc2_sdi,
    input           adc2_sdo,

    // ========================================================================
    // Ethernet RGMII
    // ========================================================================
    input           eth_rxc,
    input           eth_rx_ctl,
    input  [3:0]    eth_rxd,

    output          eth_txc,
    output          eth_tx_ctl,
    output [3:0]    eth_txd,
    output          eth_rst_n,

    // ========================================================================
    // AD5270
    // ========================================================================
    output          ad5270_sync_n,
    output          ad5270_sclk,
    output          ad5270_din,

    // ========================================================================
    // Sonar TX
    // ========================================================================
    output          sonar_tx_p,
    output          sonar_tx_n
);


// ============================================================================
// Parameters
// ============================================================================

parameter BOARD_MAC = 48'h00_11_22_33_44_55;
parameter BOARD_IP  = {8'd192, 8'd168, 8'd1, 8'd10};

parameter DES_MAC   = 48'h20_7B_D2_9C_A0_64;
parameter DES_IP    = {8'd192, 8'd168, 8'd1, 8'd102};

parameter IDELAY_VALUE = 0;


// ============================================================================
// UDP Packet Length
// ============================================================================

localparam [15:0] RAW_PACKET_BYTES     = 16'd1036;
localparam [15:0] COMPLEX_PACKET_BYTES = 16'd1028;


// ============================================================================
// ADC Data Mode
// ============================================================================

localparam ADC_MODE_RAW   = 2'd0;
localparam ADC_MODE_IQ    = 2'd1;
localparam ADC_MODE_MATCH = 2'd2;


// ============================================================================
// AD5270
// ============================================================================

parameter AD5270_CLK_HZ = 125_000_000;
parameter AD5270_SPI_HZ = 1_000_000;

parameter AD5270_DEFAULT_RES_VAL = 10'd10;

parameter AD5270_BOOT_DELAY_CYCLES =
    24'd1_250_000;

parameter [15:0] AD5270_CTRL_UNLOCK_WORD =
    16'h1C02;


// ============================================================================
// AD4000 turbo mode (2 MSPS) 参数
// ----------------------------------------------------------------------------
// SDO 采样相位微调：上板后用 ILA 扫描确定。
//   采样点 = SCK↓ + 2 拍(10ns) + taps * 78ps
//   数据有效窗口 = [SCK↓+7.5, SCK↓+11.5] ns
//   给定 2 拍延时后，ideal tap = -6.4，而 tap 只能 >=0，
//   所以默认 0 且已落在窗口内（前余量 +2.5ns / 后余量 +1.5ns）。
//   若实测偏早/偏晚，再向 1..31 调整。
// ============================================================================

parameter [4:0] ADC1_SDO_DELAY_TAPS = 5'd0;
parameter [4:0] ADC2_SDO_DELAY_TAPS = 5'd0;

// turbo 只在「RAW 模式 且 请求周期 < legacy 下限」时启用，因此
// IQ / MATCH 与 400 kS/s 的 RAW 全部走原 legacy 路径，行为完全不变。
parameter [15:0] LEGACY_MIN_PERIOD = 16'd54;


// ============================================================================
// Network
// ============================================================================

wire clk_200m;      // IDELAYE2 参考时钟（RGMII 接收路径使用）
wire clk_adc_fast;  // ADC turbo 用高速时钟（独立 BUFG，见 clk_wiz 说明）

// GMII RX
wire       gmii_rx_clk;
wire       gmii_rx_dv;
wire [7:0] gmii_rxd;

// GMII TX
wire       gmii_tx_clk;
wire       gmii_tx_en;
wire [7:0] gmii_txd;


// ============================================================================
// ARP
// ============================================================================

wire       arp_gmii_tx_en;
wire [7:0] arp_gmii_txd;

wire       arp_rx_done;
wire       arp_rx_type;

wire       arp_tx_en;
wire       arp_tx_type;
wire       arp_tx_done;

wire [47:0] src_mac;
wire [31:0] src_ip;


// ============================================================================
// ICMP
// ============================================================================

wire       icmp_gmii_tx_en;
wire [7:0] icmp_gmii_txd;

wire       icmp_rec_pkt_done;
wire       icmp_rec_en;

wire       icmp_tx_done;
wire       icmp_tx_req;
wire       icmp_tx_start_en;

wire [7:0] icmp_rec_data;

wire [15:0] icmp_rec_byte_num;
wire [15:0] icmp_tx_byte_num;


// ============================================================================
// UDP
// ============================================================================

wire       udp_gmii_tx_en;
wire [7:0] udp_gmii_txd;

wire       rec_pkt_done;
wire       udp_rec_en;

wire       udp_tx_done;
wire       udp_tx_req;

wire [7:0] udp_rec_data;

wire [15:0] rec_byte_num;


// ============================================================================
// Ethernet MUX
// ============================================================================

wire [7:0] rec_data;
wire       rec_en;
wire       tx_req;


// ============================================================================
// ADC
// ============================================================================

wire [15:0] adc1_data;
wire [15:0] adc2_data;

wire        adc_valid;


// ============================================================================
// ADC Sample Period (RX domain)
// ============================================================================

wire        adc_period_en_rx;
wire [15:0] adc_period_rx;


// ============================================================================
// IQ Mixer
// ============================================================================

wire signed [32:0] adc2_i_mix;
wire signed [32:0] adc2_q_mix;

wire               adc2_iq_valid;

wire [2:0]         iq_phase;

wire signed [16:0] adc2_ac;


// ============================================================================
// IQ FIR + Decimation
// ============================================================================

wire signed [17:0] adc2_i_mix_scaled;
wire signed [17:0] adc2_q_mix_scaled;

wire signed [17:0] adc2_i_baseband;
wire signed [17:0] adc2_q_baseband;

wire               adc2_i_baseband_valid;
wire               adc2_q_baseband_valid;
wire               adc2_baseband_valid;

wire               fir_i_ready;
wire               fir_q_ready;

wire [39:0]        fir_i_raw;
wire [39:0]        fir_q_raw;


// ============================================================================
// RX Control & PS AXI Control Signals
// ============================================================================

wire       adc_start_en_rx;
wire [1:0] adc_data_mode_rx;

wire       adc_run_udp_sys;
wire [1:0] adc_data_mode_udp_sys;
wire       sonar_tx_enable_udp_sys;
wire       ad5270_mode_udp_sys;
wire       dsp_use_sim_udp_sys;

reg        adc_run_sys;
reg  [1:0] adc_data_mode_sys;

wire       adc_run_tx;
wire       adc_path_rst_n;
reg        adc_fifo_rst;

wire       dsp_use_sim_rx;
reg        dsp_use_sim_sys;

// PS AXI-Lite Signals
wire        ps_ctrl_enable;
wire        ps_adc_run;
wire        ps_sonar_tx_en;
wire        ps_dsp_use_sim;
wire [1:0]  ps_adc_data_mode;
wire        ps_ad5270_mode;
wire [15:0] ps_adc_period;
wire        ps_ad5270_cfg_valid;
wire [9:0]  ps_ad5270_cfg_val;

wire        tvg_ram_we;
wire [11:0] tvg_ram_waddr;
wire [9:0]  tvg_ram_wdata;


// ============================================================================
// TX Control
// ============================================================================

wire sonar_tx_enable_rx;
reg  sonar_tx_enable_sys;

wire sonar_tx_active;
wire sonar_tx_start;
wire sonar_carrier_raw;

wire [31:0] sonar_tx_phase;
wire [31:0] sonar_tx_fcw;


// ============================================================================
// TX Waveform Config (5A 5A 05 ID HH LL)
// ============================================================================

wire [31:0] tx_fcw_start_rx;
wire [31:0] tx_fcw_stop_rx;
wire [31:0] tx_step_q8_rx;
wire [15:0] tx_pulse_us_rx;
wire [15:0] tx_prt_us_rx;
wire [15:0] tx_dead_clk_rx;
wire        tx_cfg_tog_rx;

wire [31:0] tx_fcw_start_sys;
wire [31:0] tx_fcw_stop_sys;
wire [31:0] tx_step_q8_sys;
wire [15:0] tx_pulse_us_sys;
wire [15:0] tx_prt_us_sys;
wire [15:0] tx_dead_clk_sys;


// ============================================================================
// Sonar Timing
// ============================================================================

wire [31:0] sonar_tx_sequence;
wire [31:0] sonar_rx_sample_cnt;

wire [31:0] sonar_absolute_sample;
wire [31:0] sonar_tx_absolute_sample;


// ============================================================================
// Matched Filter
// ============================================================================

wire signed [43:0] match_i;
wire signed [43:0] match_q;

wire               match_valid;
wire               match_busy;

wire [6:0]         match_tap;

// Debug
wire signed [15:0] mf_coeff_i;
wire signed [15:0] mf_coeff_q;

wire signed [17:0] mf_sample_i;
wire signed [17:0] mf_sample_q;

wire signed [34:0] mf_tap_real;
wire signed [34:0] mf_tap_imag;


// ============================================================================
// MATCH Output
// ============================================================================

wire signed [15:0] match_i16;
wire signed [15:0] match_q16;

wire signed [43:0] match_i_scaled;
wire signed [43:0] match_q_scaled;


// ============================================================================
// Echo Simulation
// ============================================================================

wire [15:0] sim_adc2_data;
wire [15:0] adc2_dsp_data;


// ============================================================================
// FIFO / UDP TX
// ============================================================================

wire        fifo_wr_en;
wire [31:0] fifo_din;

wire [7:0]  adc_tx_data;

wire [11:0] rd_data_count;
wire        adc_fifo_full;
wire        adc_fifo_empty;
wire        adc_fifo_wr_rst_busy;
wire        adc_fifo_rd_rst_busy;

wire [7:0]  icmp_loop_data;
wire        icmp_fifo_full;
wire        icmp_fifo_empty;
wire        icmp_fifo_wr_rst_busy;
wire        icmp_fifo_rd_rst_busy;

wire        tx_start_en;
wire [15:0] tx_byte_num;

wire [1:0]  adc_data_mode_tx;
wire [15:0] tx_packet_bytes;


// ============================================================================
// AD5270 Parser / Mode Control
// ============================================================================

wire       ad5270_cfg_valid_rx;
wire [9:0] ad5270_cfg_res_val_rx;

wire       ad5270_mode_valid_rx;
wire       ad5270_mode_rx;
reg        ad5270_mode_sys;


// ============================================================================
// AD5270 Manual Path
// ============================================================================

wire       ad5270_set_req_man;
wire [9:0] ad5270_res_val_man;
wire       ad5270_done_man;

wire       ad5270_sync_n_man;
wire       ad5270_sclk_man;
wire       ad5270_din_man;


// ============================================================================
// AD5270 TVG Path
// ============================================================================

wire       tvg_set_req;
wire [9:0] tvg_ad_code;
wire       tvg_active;
wire [11:0] tvg_lut_addr;
wire [2:0]  tvg_state_dbg;
wire [9:0]  tvg_rom_code_dbg;

wire       ad5270_done_tvg;
wire       ad5270_sync_n_tvg;
wire       ad5270_sclk_tvg;
wire       ad5270_din_tvg;


// ============================================================================
// Basic Assignments
// ============================================================================

assign eth_rst_n = sys_rst_n;

assign icmp_tx_start_en =
    icmp_rec_pkt_done;

assign icmp_tx_byte_num =
    icmp_rec_byte_num;

assign adc_path_rst_n = sys_rst_n & adc_run_sys;

assign adc2_baseband_valid =
    adc2_i_baseband_valid &
    adc2_q_baseband_valid;

assign tx_byte_num = tx_packet_bytes;


// ============================================================================
// CDC : RX Control (UDP -> sys_clk)
// ============================================================================

cdc_sync u_adc_run_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (adc_start_en_rx),
    .dout  (adc_run_udp_sys)
);

cdc_sync u_adc_mode0_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (adc_data_mode_rx[0]),
    .dout  (adc_data_mode_udp_sys[0])
);

cdc_sync u_adc_mode1_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (adc_data_mode_rx[1]),
    .dout  (adc_data_mode_udp_sys[1])
);

cdc_sync u_sonar_tx_enable_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (sonar_tx_enable_rx),
    .dout  (sonar_tx_enable_udp_sys)
);

cdc_sync u_ad5270_mode_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (ad5270_mode_rx),
    .dout  (ad5270_mode_udp_sys)
);

cdc_sync u_dsp_use_sim_sync (
    .clk   (sys_clk),
    .rst_n (sys_rst_n),
    .din   (dsp_use_sim_rx),
    .dout  (dsp_use_sim_udp_sys)
);


// ============================================================================
// MUX : PS AXI Control vs UDP Control (in sys_clk domain)
// ============================================================================

// Register the selected control values in sys_clk before crossing to
// gmii_tx_clk. This removes combinational logic from the CDC launch paths.
always @(posedge sys_clk) begin
    if (!sys_rst_n) begin
        adc_run_sys       <= 1'b0;
        adc_data_mode_sys <= ADC_MODE_RAW;
        sonar_tx_enable_sys <= 1'b0;
        ad5270_mode_sys   <= 1'b0;
        dsp_use_sim_sys   <= 1'b0;
    end else begin
        adc_run_sys <= ps_ctrl_enable ? ps_adc_run : adc_run_udp_sys;
        adc_data_mode_sys <= ps_ctrl_enable ? ps_adc_data_mode : adc_data_mode_udp_sys;
        sonar_tx_enable_sys <= ps_ctrl_enable ? ps_sonar_tx_en : sonar_tx_enable_udp_sys;
        ad5270_mode_sys <= ps_ctrl_enable ? ps_ad5270_mode : ad5270_mode_udp_sys;
        dsp_use_sim_sys <= ps_ctrl_enable ? ps_dsp_use_sim : dsp_use_sim_udp_sys;
    end
end

// Hold the ADC FIFO in reset until the registered acquisition control is active.
// The FIFO IP then synchronizes this reset into its read-clock domain.
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n)
        adc_fifo_rst <= 1'b1;
    else
        adc_fifo_rst <= ~adc_run_sys;
end


// ============================================================================
// CDC : ADC Data Mode & Run to TX Clock Domain (sys_clk -> gmii_tx_clk)
// ============================================================================

cdc_sync u_adc_mode_tx0_sync (
    .clk   (gmii_tx_clk),
    .rst_n (sys_rst_n),
    .din   (adc_data_mode_sys[0]),
    .dout  (adc_data_mode_tx[0])
);

cdc_sync u_adc_mode_tx1_sync (
    .clk   (gmii_tx_clk),
    .rst_n (sys_rst_n),
    .din   (adc_data_mode_sys[1]),
    .dout  (adc_data_mode_tx[1])
);

assign tx_packet_bytes =
    (adc_data_mode_tx == ADC_MODE_RAW) ? RAW_PACKET_BYTES :
    COMPLEX_PACKET_BYTES;

cdc_sync u_adc_run_tx_sync (
    .clk   (gmii_tx_clk),
    .rst_n (sys_rst_n),
    .din   (adc_run_sys),
    .dout  (adc_run_tx)
);


// ============================================================================
// LFM TX Waveform Config Parser (gmii_rx_clk domain)
// ============================================================================

udp_tx_cfg_parser u_tx_cfg_parser (
    .clk          (gmii_rx_clk),
    .rst_n        (sys_rst_n),

    .rx_en        (udp_rec_en),
    .rx_data      (udp_rec_data),
    .rx_pkt_done  (rec_pkt_done),
    .rx_byte_num  (rec_byte_num),

    .cfg_fcw_start (tx_fcw_start_rx),
    .cfg_fcw_stop  (tx_fcw_stop_rx),
    .cfg_step_q8   (tx_step_q8_rx),
    .cfg_pulse_us  (tx_pulse_us_rx),
    .cfg_prt_us    (tx_prt_us_rx),
    .cfg_dead_clk  (tx_dead_clk_rx),

    .cfg_tog       (tx_cfg_tog_rx)
);


// ============================================================================
// TX Waveform Config : RX -> SYS CDC
//   解析器先更新 cfg_*，下一拍翻转 cfg_tog。sys 域同步 toggle，
//   边沿到来时采样整组参数，避免 32-bit 总线撕裂。
// ============================================================================

// Bundled-data CDC: source registers remain stable until the synchronized
// commit toggle arrives. Mark both sampling stages for CDC analysis.
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [3:0] tx_cfg_tog_sync;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [31:0] tx_fcw_start_meta, tx_fcw_start_hold;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [31:0] tx_fcw_stop_meta,  tx_fcw_stop_hold;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [31:0] tx_step_q8_meta,   tx_step_q8_hold;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [15:0] tx_pulse_us_meta,  tx_pulse_us_hold;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [15:0] tx_prt_us_meta,    tx_prt_us_hold;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [15:0] tx_dead_clk_meta,  tx_dead_clk_hold;

wire tx_cfg_commit =
    tx_cfg_tog_sync[3] ^ tx_cfg_tog_sync[2];

always @(posedge sys_clk) begin
    if (!sys_rst_n) begin
        tx_cfg_tog_sync   <= 4'b0000;
        tx_fcw_start_meta <= 32'd11166915;
        tx_fcw_start_hold <= 32'd11166915;
        tx_fcw_stop_meta  <= 32'd14602889;
        tx_fcw_stop_hold  <= 32'd14602889;
        tx_step_q8_meta   <= 32'd17592;
        tx_step_q8_hold   <= 32'd17592;
        tx_pulse_us_meta  <= 16'd1000;
        tx_pulse_us_hold  <= 16'd1000;
        tx_prt_us_meta    <= 16'd20000;
        tx_prt_us_hold    <= 16'd20000;
        tx_dead_clk_meta  <= 16'd10;
        tx_dead_clk_hold  <= 16'd10;
    end
    else begin
        tx_cfg_tog_sync   <= {tx_cfg_tog_sync[2:0], tx_cfg_tog_rx};

        tx_fcw_start_meta <= tx_fcw_start_rx;
        tx_fcw_stop_meta  <= tx_fcw_stop_rx;
        tx_step_q8_meta   <= tx_step_q8_rx;
        tx_pulse_us_meta  <= tx_pulse_us_rx;
        tx_prt_us_meta    <= tx_prt_us_rx;
        tx_dead_clk_meta  <= tx_dead_clk_rx;

        if (tx_cfg_commit) begin
            tx_fcw_start_hold <= tx_fcw_start_meta;
            tx_fcw_stop_hold  <= tx_fcw_stop_meta;
            tx_step_q8_hold   <= tx_step_q8_meta;
            tx_pulse_us_hold  <= tx_pulse_us_meta;
            tx_prt_us_hold    <= tx_prt_us_meta;
            tx_dead_clk_hold  <= tx_dead_clk_meta;
        end
    end
end

assign tx_fcw_start_sys = tx_fcw_start_hold;
assign tx_fcw_stop_sys  = tx_fcw_stop_hold;
assign tx_step_q8_sys   = tx_step_q8_hold;
assign tx_pulse_us_sys  = tx_pulse_us_hold;
assign tx_prt_us_sys    = tx_prt_us_hold;
assign tx_dead_clk_sys  = tx_dead_clk_hold;


// ============================================================================
// LFM TX
// ============================================================================

sonar_lfm_tx u_sonar_lfm_tx (
    .clk            (sys_clk),
    .rst_n          (sys_rst_n),

    .tx_enable      (sonar_tx_enable_sys),

    .cfg_fcw_start  (tx_fcw_start_sys),
    .cfg_fcw_stop   (tx_fcw_stop_sys),
    .cfg_step_q8    (tx_step_q8_sys),
    .cfg_pulse_us   (tx_pulse_us_sys),
    .cfg_prt_us     (tx_prt_us_sys),
    .cfg_dead_clk   (tx_dead_clk_sys),

    .tx_p           (sonar_tx_p),
    .tx_n           (sonar_tx_n),

    .tx_active      (sonar_tx_active),
    .tx_start_pulse (sonar_tx_start),

    .carrier_raw    (sonar_carrier_raw),

    .debug_phase    (sonar_tx_phase),
    .debug_fcw      (sonar_tx_fcw),
    .debug_side     ()
);


// ============================================================================
// Sonar RX Timing
// ============================================================================

sonar_rx_timing u_sonar_rx_timing (
    .clk                 (sys_clk),
    .rst_n               (sys_rst_n),

    .tx_start_pulse      (sonar_tx_start),
    .adc_valid           (adc_valid),

    .tx_sequence         (sonar_tx_sequence),
    .rx_sample_cnt       (sonar_rx_sample_cnt),

    .absolute_sample_cnt (sonar_absolute_sample),
    .tx_absolute_sample  (sonar_tx_absolute_sample)
);


// ============================================================================
// AD5270 UDP Parser
//   5A 5A 02 01 HH LL : 固定 code
//   5A 5A 02 02 MM 00 : 模式切换
// ============================================================================

udp_ad5270_cfg_parser u_ad5270_parser (
    .clk         (gmii_rx_clk),
    .rst_n       (sys_rst_n),

    .rx_en       (udp_rec_en),
    .rx_data     (udp_rec_data),

    .rx_pkt_done (rec_pkt_done),
    .rx_byte_num (rec_byte_num),

    .cfg_valid   (ad5270_cfg_valid_rx),
    .cfg_res_val (ad5270_cfg_res_val_rx),

    .mode_valid  (ad5270_mode_valid_rx),
    .ad5270_mode (ad5270_mode_rx)
);


// ============================================================================
// AD5270 Manual Path
// ============================================================================

ad5270_ctrl #(
    .BOOT_DELAY_CYCLES (
        AD5270_BOOT_DELAY_CYCLES
    ),
    .DEFAULT_RES_VAL (
        AD5270_DEFAULT_RES_VAL
    )
)
u_ad5270_ctrl (
    .clk         (gmii_rx_clk),
    .rst_n       (sys_rst_n & ~ad5270_mode_rx),

    .cfg_valid   (ad5270_cfg_valid_rx & ~ad5270_mode_rx),
    .cfg_res_val (ad5270_cfg_res_val_rx),

    .set_done    (ad5270_done_man),

    .set_req     (ad5270_set_req_man),
    .res_val     (ad5270_res_val_man)
);


ad5270_driver #(
    .CLK_HZ           (AD5270_CLK_HZ),
    .SPI_HZ           (AD5270_SPI_HZ),
    .T7_HOLD_CYCLES   (10),
    .GAP_CYCLES       (50),
    .CTRL_UNLOCK_WORD (AD5270_CTRL_UNLOCK_WORD)
)
u_ad5270_driver_man (
    .clk        (gmii_rx_clk),
    .rst_n      (sys_rst_n & ~ad5270_mode_rx),

    .set_req    (ad5270_set_req_man),
    .res_val    (ad5270_res_val_man),

    .set_done   (ad5270_done_man),

    .spi_sync_n (ad5270_sync_n_man),
    .spi_sclk   (ad5270_sclk_man),
    .spi_mosi   (ad5270_din_man)
);


// ============================================================================
// TVG / AD5270 (Dynamic BRAM Version)
// ============================================================================

tvg_lut_player #(
    .CLK_HZ     (50_000_000),
    .UPDATE_US  (1000),
    .ADDR_WIDTH (12),
    .DATA_WIDTH (10),
    .ROM_DEPTH  (2667),
    .SAFE_CODE  (AD5270_DEFAULT_RES_VAL)
)
u_tvg_lut_player (
    .clk          (sys_clk),
    .rst_n        (sys_rst_n),

    .tx_start     (sonar_tx_start),
    .tvg_enable   (adc_run_sys & sonar_tx_enable_sys & ad5270_mode_sys),

    // PS 动态刷写 TVG RAM 接口
    .ram_we       (tvg_ram_we),
    .ram_waddr    (tvg_ram_waddr),
    .ram_wdata    (tvg_ram_wdata),

    .set_req      (tvg_set_req),
    .ad_code      (tvg_ad_code),
    .set_done     (ad5270_done_tvg),

    .tvg_active   (tvg_active),
    .lut_addr     (tvg_lut_addr),

    .state_dbg    (tvg_state_dbg),
    .rom_code_dbg (tvg_rom_code_dbg)
);


ad5270_driver #(
    .CLK_HZ           (50_000_000),
    .SPI_HZ           (1_000_000),
    .T7_HOLD_CYCLES   (10),
    .GAP_CYCLES       (50),
    .CTRL_UNLOCK_WORD (AD5270_CTRL_UNLOCK_WORD)
)
u_ad5270_driver_tvg (
    .clk        (sys_clk),
    .rst_n      (sys_rst_n & ad5270_mode_sys),

    .set_req    (tvg_set_req),
    .res_val    (tvg_ad_code),

    .set_done   (ad5270_done_tvg),

    .spi_sync_n (ad5270_sync_n_tvg),
    .spi_sclk   (ad5270_sclk_tvg),
    .spi_mosi   (ad5270_din_tvg)
);


// ============================================================================
// AD5270 Output MUX
// ============================================================================

assign ad5270_sync_n =
    (ad5270_mode_sys) ? ad5270_sync_n_tvg : ad5270_sync_n_man;

assign ad5270_sclk =
    (ad5270_mode_sys) ? ad5270_sclk_tvg : ad5270_sclk_man;

assign ad5270_din =
    (ad5270_mode_sys) ? ad5270_din_tvg : ad5270_din_man;


// ============================================================================
// ILA for TVG
// ============================================================================

ila_tvg u_ila_tvg (
    .clk    (sys_clk),

    .probe0 (sonar_tx_start),
    .probe1 (tvg_active),
    .probe2 (tvg_lut_addr),
    .probe3 (tvg_rom_code_dbg),
    .probe4 (tvg_ad_code),
    .probe5 (tvg_set_req),
    .probe6 (ad5270_done_tvg),
    .probe7 (ad5270_sync_n_tvg),
    .probe8 (ad5270_sclk_tvg),
    .probe9 (ad5270_din_tvg),
    .probe10(tvg_state_dbg)
);


// ============================================================================
// ADC Sample Period : RX -> SYS CDC & MUX
// ============================================================================

reg        adc_period_tog_rx;

always @(posedge gmii_rx_clk) begin
    if (!sys_rst_n)
        adc_period_tog_rx <= 1'b0;
    else if (adc_period_en_rx)
        adc_period_tog_rx <= ~adc_period_tog_rx;
end


// ADC sample-period bus is held stable by the RX parser until its toggle
// crosses; these two stages capture the bundled bus before commit is applied.
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [3:0] adc_period_tog_sync;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [15:0] adc_period_meta;
(* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [15:0] adc_period_sys;

always @(posedge sys_clk) begin
    if (!sys_rst_n) begin
        adc_period_tog_sync <= 4'b0000;
        adc_period_meta     <= 16'd0;
        adc_period_sys      <= 16'd0;
    end else begin
        adc_period_tog_sync <= {
            adc_period_tog_sync[2:0],
            adc_period_tog_rx
        };

        adc_period_meta <= adc_period_rx;
        adc_period_sys  <= adc_period_meta;
    end
end

wire adc_period_evt =
    adc_period_tog_sync[3] ^ adc_period_tog_sync[2];


reg [15:0] adc_period_cfg;

always @(posedge sys_clk) begin
    if (!sys_rst_n)
        adc_period_cfg <= 16'd125;      // 默认 400 kS/s
    else if (adc_period_evt)
        adc_period_cfg <= adc_period_sys;
end

wire [15:0] adc_period_final =
    ps_ctrl_enable ? ps_adc_period : adc_period_cfg;


// ============================================================================
// ADC turbo 模式判定
//   仅当 数据模式 = RAW 且 请求周期小于 legacy 下限时启用 turbo。
//   IQ / MATCH 的 DSP 链按 400 kS/s 硬设计，必须留在 legacy 路径。
// ============================================================================

wire adc_turbo_active =
    (adc_data_mode_sys == ADC_MODE_RAW) &&
    (adc_period_final < LEGACY_MIN_PERIOD) &&
    (adc_period_final != 16'd0);


// ============================================================================
// ADC
// ============================================================================

ad4000_driver u_ad4000 (
    .clk           (sys_clk),
    .rst_n         (adc_path_rst_n),
    .clk_fast      (clk_adc_fast),

    .sample_period (adc_period_final),
    .turbo_en      (adc_turbo_active),

    .sdo_delay_taps1 (ADC1_SDO_DELAY_TAPS),
    .sdo_delay_taps2 (ADC2_SDO_DELAY_TAPS),

    .adc1_cnv      (adc1_cnv),
    .adc1_sck      (adc1_sck),
    .adc1_sdi      (adc1_sdi),
    .adc1_sdo      (adc1_sdo),

    .adc2_cnv      (adc2_cnv),
    .adc2_sck      (adc2_sck),
    .adc2_sdi      (adc2_sdi),
    .adc2_sdo      (adc2_sdo),

    .adc1_data     (adc1_data),
    .adc2_data     (adc2_data),

    .adc_valid     (adc_valid),

    .cfg_done      (),
    .dbg_state     ()
);


// ============================================================================
// Echo Simulator
// ============================================================================

sonar_echo_simulator #(
    .DELAY_SAMPLES  (1200),
    .ECHO_AMPLITUDE (8000)
)
u_sonar_echo_simulator (
    .clk          (sys_clk),
    .rst_n        (adc_path_rst_n),

    .adc_valid    (adc_valid),

    .tx_active    (sonar_tx_active),
    .tx_carrier   (sonar_carrier_raw),

    .sim_adc_data (sim_adc2_data)
);


// ============================================================================
// DSP Input Selection
// ============================================================================

assign adc2_dsp_data =
    dsp_use_sim_sys ?
    sim_adc2_data :
    adc2_data;


// ============================================================================
// IQ Mixer
// ============================================================================

adc_iq_mixer u_adc2_iq_mixer (
    .clk          (sys_clk),
    .rst_n        (adc_path_rst_n),

    .adc_data     (adc2_dsp_data),
    .adc_valid    (adc_valid),

    .i_data       (adc2_i_mix),
    .q_data       (adc2_q_mix),

    .iq_valid     (adc2_iq_valid),

    .debug_phase  (iq_phase),
    .debug_adc_ac (adc2_ac)
);


// ============================================================================
// IQ FIR + Decimation / 4
// ============================================================================

adc_iq_fir u_adc2_iq_fir (
    .clk              (sys_clk),
    .rst_n            (adc_path_rst_n),

    .i_mix            (adc2_i_mix),
    .q_mix            (adc2_q_mix),

    .iq_valid         (adc2_iq_valid),

    .i_mix_scaled     (adc2_i_mix_scaled),
    .q_mix_scaled     (adc2_q_mix_scaled),

    .i_baseband       (adc2_i_baseband),
    .q_baseband       (adc2_q_baseband),

    .i_baseband_valid (adc2_i_baseband_valid),
    .q_baseband_valid (adc2_q_baseband_valid),

    .fir_i_ready      (fir_i_ready),
    .fir_q_ready      (fir_q_ready),

    .fir_i_raw        (fir_i_raw),
    .fir_q_raw        (fir_q_raw)
);


// ============================================================================
// Complex Matched Filter
// ============================================================================

iq_matched_filter #(
    .TAPS (100)
)
u_iq_matched_filter (
    .clk            (sys_clk),
    .rst_n          (adc_path_rst_n),

    .i_in           (adc2_i_baseband),
    .q_in           (adc2_q_baseband),

    .in_valid       (adc2_baseband_valid),

    .match_i        (match_i),
    .match_q        (match_q),

    .match_valid    (match_valid),

    .busy           (match_busy),

    .debug_tap      (match_tap),

    .debug_coeff_i  (mf_coeff_i),
    .debug_coeff_q  (mf_coeff_q),

    .debug_sample_i (mf_sample_i),
    .debug_sample_q (mf_sample_q),

    .debug_tap_real (mf_tap_real),
    .debug_tap_imag (mf_tap_imag)
);


// ============================================================================
// MATCH Scaling
// ============================================================================

assign match_i_scaled =
    match_i >>> 19;

assign match_q_scaled =
    match_q >>> 19;


// ============================================================================
// 44bit -> 16bit Saturation
// ============================================================================

function signed [15:0] sat44_to16;
    input signed [43:0] x;
    begin
        if (x > 44'sd32767)
            sat44_to16 = 16'sh7FFF;
        else if (x < -44'sd32768)
            sat44_to16 = -16'sd32768;
        else
            sat44_to16 = x[15:0];
    end
endfunction


assign match_i16 =
    sat44_to16(match_i_scaled);

assign match_q16 =
    sat44_to16(match_q_scaled);


// ============================================================================
// Packet Builder
// ============================================================================

adc_packet_builder u_packet_builder (
    .clk                 (sys_clk),
    .rst_n               (adc_path_rst_n),

    .adc_start_en        (adc_run_sys && !adc_fifo_wr_rst_busy),

    .data_mode           (adc_data_mode_sys),

    .adc1_data           (adc1_data),
    .adc2_data           (adc2_data),

    .adc_valid           (adc_valid),

    .i_baseband          (adc2_i_baseband),
    .q_baseband          (adc2_q_baseband),

    .iq_valid            (adc2_baseband_valid),

    .match_i             (match_i16),
    .match_q             (match_q16),

    .match_valid         (match_valid),

    .absolute_sample_cnt (sonar_absolute_sample),
    .tx_absolute_sample  (sonar_tx_absolute_sample),

    .fifo_din            (fifo_din),
    .fifo_wr_en          (fifo_wr_en)
);


// ============================================================================
// ADC FIFO
// ============================================================================

fifo_32to8 u_adc_fifo (
    .rst           (adc_fifo_rst),

    .wr_clk        (sys_clk),
    .rd_clk        (gmii_tx_clk),

    .din           (fifo_din),

    // Never issue illegal FIFO writes/reads. The packet scheduler only
    // starts a UDP frame after a complete packet is buffered.
    .wr_en         (fifo_wr_en && !adc_fifo_full && !adc_fifo_wr_rst_busy),
    .rd_en         (udp_tx_req && !adc_fifo_empty && !adc_fifo_rd_rst_busy),

    .dout          (adc_tx_data),

    .full          (adc_fifo_full),
    .empty         (adc_fifo_empty),

    .rd_data_count (rd_data_count),

    .wr_rst_busy   (adc_fifo_wr_rst_busy),
    .rd_rst_busy   (adc_fifo_rd_rst_busy)
);


// ============================================================================
// ICMP FIFO
// ============================================================================

async_fifo_2048x8b u_icmp_fifo (
    .rst    (~sys_rst_n),

    .wr_clk (gmii_rx_clk),
    .rd_clk (gmii_tx_clk),

    .din    (rec_data),

    .wr_en  (rec_en && !icmp_fifo_full && !icmp_fifo_wr_rst_busy),
    .rd_en  (icmp_tx_req && !icmp_fifo_empty && !icmp_fifo_rd_rst_busy),

    .dout   (icmp_loop_data),

    .full   (icmp_fifo_full),
    .empty  (icmp_fifo_empty),
    .wr_rst_busy (icmp_fifo_wr_rst_busy),
    .rd_rst_busy (icmp_fifo_rd_rst_busy)
);


// ============================================================================
// UDP TX Scheduler
// ============================================================================

udp_tx_scheduler #(
    .COOLDOWN_CYCLES (
        16'd12500
    )
)
u_udp_tx_scheduler (
    .gmii_tx_clk      (gmii_tx_clk),
    .gmii_rx_clk      (gmii_rx_clk),
    .rst_n            (sys_rst_n),

    .adc_run_tx       (adc_run_tx),

    .packet_bytes     (tx_packet_bytes),

    .rd_data_count    (rd_data_count),

    .udp_tx_done      (udp_tx_done),

    .arp_tx_en        (arp_tx_en),
    .arp_tx_done      (arp_tx_done),

    .icmp_tx_start_en (icmp_tx_start_en),
    .icmp_tx_done     (icmp_tx_done),

    .tx_start_en      (tx_start_en)
);


// ============================================================================
// Clock Wizard
// ============================================================================

clk_wiz_0 u_clk_wiz_0 (
    .clk_out1 (clk_200m),

    .reset    (~sys_rst_n),

    .locked   (),

    .clk_in1  (sys_clk)
);


// ============================================================================
// ADC 高速时钟（turbo mode）
// ----------------------------------------------------------------------------
// ⚠ 需要在 clk_wiz_0 里【新增一路 200 MHz 输出】并接到 clk_adc_fast。
//   不能在 RTL 里用 assign 直接并到 clk_200m：同一根线驱动两个 BUFG 会造成
//   "clock has multiple drivers" 且 IDELAYCTRL 的参考时钟会变成高扇出网络。
//   操作：Vivado 打开 clk_wiz_0 -> Output Clocks -> 勾选 clk_out2 = 200 MHz
//         -> 端口名改成 clk_adc_fast -> 重新生成 IP。
//   若暂时只跑 legacy / IQ-MATCH，可先把下面这行保持原样（clk_adc_fast 悬空），
//   turbo 路径不会被例化使用不会影响综合，但仍建议接上以通过时序检查。
// ============================================================================
assign clk_adc_fast = clk_200m;


// ============================================================================
// GMII -> RGMII
// ============================================================================

gmii_to_rgmii #(
    .IDELAY_VALUE (
        IDELAY_VALUE
    )
)
u_gmii_to_rgmii (
    .idelay_clk   (clk_200m),

    .gmii_rx_clk  (gmii_rx_clk),
    .gmii_rx_dv   (gmii_rx_dv),
    .gmii_rxd     (gmii_rxd),

    .gmii_tx_clk  (gmii_tx_clk),
    .gmii_tx_en   (gmii_tx_en),
    .gmii_txd     (gmii_txd),

    .rgmii_rxc    (eth_rxc),
    .rgmii_rx_ctl (eth_rx_ctl),
    .rgmii_rxd    (eth_rxd),

    .rgmii_txc    (eth_txc),
    .rgmii_tx_ctl (eth_tx_ctl),
    .rgmii_txd    (eth_txd)
);


// ============================================================================
// ARP
// ============================================================================

arp #(
    .BOARD_MAC (BOARD_MAC),
    .BOARD_IP  (BOARD_IP),

    .DES_MAC   (DES_MAC),
    .DES_IP    (DES_IP)
)
u_arp (
    .rst_n       (sys_rst_n),

    .gmii_rx_clk (gmii_rx_clk),
    .gmii_rx_dv  (gmii_rx_dv),
    .gmii_rxd    (gmii_rxd),

    .gmii_tx_clk (gmii_tx_clk),

    .gmii_tx_en  (arp_gmii_tx_en),
    .gmii_txd    (arp_gmii_txd),

    .arp_rx_done (arp_rx_done),
    .arp_rx_type (arp_rx_type),

    .src_mac     (src_mac),
    .src_ip      (src_ip),

    .arp_tx_en   (arp_tx_en),
    .arp_tx_type (arp_tx_type),

    .des_mac     (DES_MAC),
    .des_ip      (DES_IP),

    .tx_done     (arp_tx_done)
);


// ============================================================================
// ICMP
// ============================================================================

icmp #(
    .BOARD_MAC (BOARD_MAC),
    .BOARD_IP  (BOARD_IP),

    .DES_MAC   (DES_MAC),
    .DES_IP    (DES_IP)
)
u_icmp (
    .rst_n        (sys_rst_n),

    .gmii_rx_clk  (gmii_rx_clk),

    .gmii_rx_dv   (gmii_rx_dv),
    .gmii_rxd     (gmii_rxd),

    .gmii_tx_clk  (gmii_tx_clk),

    .gmii_tx_en   (icmp_gmii_tx_en),
    .gmii_txd     (icmp_gmii_txd),

    .rec_pkt_done (icmp_rec_pkt_done),

    .rec_en       (icmp_rec_en),
    .rec_data     (icmp_rec_data),
    .rec_byte_num (icmp_rec_byte_num),

    .tx_start_en  (icmp_tx_start_en),

    .tx_data      (icmp_loop_data),
    .tx_byte_num  (icmp_tx_byte_num),

    .des_mac      (DES_MAC),
    .des_ip       (DES_IP),

    .tx_done      (icmp_tx_done),
    .tx_req       (icmp_tx_req)
);


// ============================================================================
// UDP
// ============================================================================

udp #(
    .BOARD_MAC (BOARD_MAC),
    .BOARD_IP  (BOARD_IP),

    .DES_MAC   (DES_MAC),
    .DES_IP    (DES_IP)
)
u_udp (
    .rst_n           (sys_rst_n),

    .gmii_rx_clk     (gmii_rx_clk),

    .gmii_rx_dv      (gmii_rx_dv),
    .gmii_rxd        (gmii_rxd),

    .gmii_tx_clk     (gmii_tx_clk),

    .gmii_tx_en      (udp_gmii_tx_en),
    .gmii_txd        (udp_gmii_txd),

    .rec_pkt_done    (rec_pkt_done),

    .rec_en          (udp_rec_en),
    .rec_data        (udp_rec_data),
    .rec_byte_num    (rec_byte_num),

    .tx_start_en     (tx_start_en),

    .tx_data         (adc_tx_data),
    .tx_byte_num     (tx_byte_num),

    .des_mac         (DES_MAC),
    .des_ip          (DES_IP),

    .tx_done         (udp_tx_done),
    .tx_req          (udp_tx_req),

    .adc_start_en    (adc_start_en_rx),
    .adc_data_mode   (adc_data_mode_rx),

    .sonar_tx_enable (sonar_tx_enable_rx),

    .adc_period_en   (adc_period_en_rx),
    .adc_period      (adc_period_rx),

    .dsp_use_sim     (dsp_use_sim_rx)
);


// ============================================================================
// Ethernet MUX
// ============================================================================

eth_ctrl u_eth_ctrl (
    .clk              (gmii_rx_clk),
    .rst_n            (sys_rst_n),

    // ARP
    .arp_rx_done      (arp_rx_done),
    .arp_rx_type      (arp_rx_type),

    .arp_tx_en        (arp_tx_en),
    .arp_tx_type      (arp_tx_type),
    .arp_tx_done      (arp_tx_done),

    .arp_gmii_tx_en   (arp_gmii_tx_en),
    .arp_gmii_txd     (arp_gmii_txd),

    // ICMP
    .icmp_tx_start_en (icmp_tx_start_en),
    .icmp_tx_done     (icmp_tx_done),

    .icmp_gmii_tx_en  (icmp_gmii_tx_en),
    .icmp_gmii_txd    (icmp_gmii_txd),

    .icmp_rec_en      (icmp_rec_en),
    .icmp_rec_data    (icmp_rec_data),

    .icmp_tx_req      (icmp_tx_req),
    .icmp_tx_data     (),

    // UDP
    .udp_tx_start_en  (tx_start_en),
    .udp_tx_done      (udp_tx_done),

    .udp_gmii_tx_en   (udp_gmii_tx_en),
    .udp_gmii_txd     (udp_gmii_txd),

    .udp_rec_data     (udp_rec_data),
    .udp_rec_en       (udp_rec_en),

    .udp_tx_req       (udp_tx_req),
    .udp_tx_data      (),

    // RX MUX
    .rec_data         (rec_data),
    .rec_en           (rec_en),

    // TX MUX
    .tx_req           (tx_req),
    .tx_data          (8'd0),

    // GMII
    .gmii_tx_en       (gmii_tx_en),
    .gmii_txd         (gmii_txd)
);


// ============================================================================
// Zynq PS Block Design Wrapper (匹配自动导出的 _0 后缀端口)
// ============================================================================

design_1_wrapper u_ps_system (
    .DDR_addr              (DDR_addr),
    .DDR_ba                (DDR_ba),
    .DDR_cas_n             (DDR_cas_n),
    .DDR_ck_n              (DDR_ck_n),
    .DDR_ck_p              (DDR_ck_p),
    .DDR_cke               (DDR_cke),
    .DDR_cs_n              (DDR_cs_n),
    .DDR_dm                (DDR_dm),
    .DDR_dq                (DDR_dq),
    .DDR_dqs_n             (DDR_dqs_n),
    .DDR_dqs_p             (DDR_dqs_p),
    .DDR_odt               (DDR_odt),
    .DDR_ras_n             (DDR_ras_n),
    .DDR_reset_n           (DDR_reset_n),
    .DDR_we_n              (DDR_we_n),
    .FIXED_IO_ddr_vrn      (FIXED_IO_ddr_vrn),
    .FIXED_IO_ddr_vrp      (FIXED_IO_ddr_vrp),
    .FIXED_IO_mio          (FIXED_IO_mio),
    .FIXED_IO_ps_clk       (FIXED_IO_ps_clk),
    .FIXED_IO_ps_porb      (FIXED_IO_ps_porb),
    .FIXED_IO_ps_srstb     (FIXED_IO_ps_srstb),

    .sys_clk               (sys_clk),

    .ps_ctrl_enable_0      (ps_ctrl_enable),
    .ps_adc_run_0          (ps_adc_run),
    .ps_sonar_tx_en_0      (ps_sonar_tx_en),
    .ps_dsp_use_sim_0      (ps_dsp_use_sim),
    .ps_adc_data_mode_0    (ps_adc_data_mode),
    .ps_ad5270_mode_0      (ps_ad5270_mode),
    .ps_adc_period_0       (ps_adc_period),
    .ps_ad5270_cfg_valid_0 (ps_ad5270_cfg_valid),
    .ps_ad5270_cfg_val_0   (ps_ad5270_cfg_val),

    .tvg_ram_we_0          (tvg_ram_we),
    .tvg_ram_waddr_0       (tvg_ram_waddr),
    .tvg_ram_wdata_0       (tvg_ram_wdata),

    .status_tx_seq_0       (sonar_tx_sequence),
    .status_abs_sample_0   (sonar_absolute_sample)
);

endmodule