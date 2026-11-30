//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Thu Nov  5 13:52:56 2026
//Host        : t68XM running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (DDR_addr,
    DDR_ba,
    DDR_cas_n,
    DDR_ck_n,
    DDR_ck_p,
    DDR_cke,
    DDR_cs_n,
    DDR_dm,
    DDR_dq,
    DDR_dqs_n,
    DDR_dqs_p,
    DDR_odt,
    DDR_ras_n,
    DDR_reset_n,
    DDR_we_n,
    FIXED_IO_ddr_vrn,
    FIXED_IO_ddr_vrp,
    FIXED_IO_mio,
    FIXED_IO_ps_clk,
    FIXED_IO_ps_porb,
    FIXED_IO_ps_srstb,
    ps_ad5270_cfg_val_0,
    ps_ad5270_cfg_valid_0,
    ps_ad5270_mode_0,
    ps_adc_data_mode_0,
    ps_adc_period_0,
    ps_adc_run_0,
    ps_ctrl_enable_0,
    ps_dsp_use_sim_0,
    ps_sonar_tx_en_0,
    status_abs_sample_0,
    status_tx_seq_0,
    sys_clk,
    tvg_ram_waddr_0,
    tvg_ram_wdata_0,
    tvg_ram_we_0);
  inout [14:0]DDR_addr;
  inout [2:0]DDR_ba;
  inout DDR_cas_n;
  inout DDR_ck_n;
  inout DDR_ck_p;
  inout DDR_cke;
  inout DDR_cs_n;
  inout [3:0]DDR_dm;
  inout [31:0]DDR_dq;
  inout [3:0]DDR_dqs_n;
  inout [3:0]DDR_dqs_p;
  inout DDR_odt;
  inout DDR_ras_n;
  inout DDR_reset_n;
  inout DDR_we_n;
  inout FIXED_IO_ddr_vrn;
  inout FIXED_IO_ddr_vrp;
  inout [53:0]FIXED_IO_mio;
  inout FIXED_IO_ps_clk;
  inout FIXED_IO_ps_porb;
  inout FIXED_IO_ps_srstb;
  output [9:0]ps_ad5270_cfg_val_0;
  output ps_ad5270_cfg_valid_0;
  output ps_ad5270_mode_0;
  output [1:0]ps_adc_data_mode_0;
  output [15:0]ps_adc_period_0;
  output ps_adc_run_0;
  output ps_ctrl_enable_0;
  output ps_dsp_use_sim_0;
  output ps_sonar_tx_en_0;
  input [31:0]status_abs_sample_0;
  input [31:0]status_tx_seq_0;
  input sys_clk;
  output [11:0]tvg_ram_waddr_0;
  output [9:0]tvg_ram_wdata_0;
  output tvg_ram_we_0;

  wire [14:0]DDR_addr;
  wire [2:0]DDR_ba;
  wire DDR_cas_n;
  wire DDR_ck_n;
  wire DDR_ck_p;
  wire DDR_cke;
  wire DDR_cs_n;
  wire [3:0]DDR_dm;
  wire [31:0]DDR_dq;
  wire [3:0]DDR_dqs_n;
  wire [3:0]DDR_dqs_p;
  wire DDR_odt;
  wire DDR_ras_n;
  wire DDR_reset_n;
  wire DDR_we_n;
  wire FIXED_IO_ddr_vrn;
  wire FIXED_IO_ddr_vrp;
  wire [53:0]FIXED_IO_mio;
  wire FIXED_IO_ps_clk;
  wire FIXED_IO_ps_porb;
  wire FIXED_IO_ps_srstb;
  wire [9:0]ps_ad5270_cfg_val_0;
  wire ps_ad5270_cfg_valid_0;
  wire ps_ad5270_mode_0;
  wire [1:0]ps_adc_data_mode_0;
  wire [15:0]ps_adc_period_0;
  wire ps_adc_run_0;
  wire ps_ctrl_enable_0;
  wire ps_dsp_use_sim_0;
  wire ps_sonar_tx_en_0;
  wire [31:0]status_abs_sample_0;
  wire [31:0]status_tx_seq_0;
  wire sys_clk;
  wire [11:0]tvg_ram_waddr_0;
  wire [9:0]tvg_ram_wdata_0;
  wire tvg_ram_we_0;

  design_1 design_1_i
       (.DDR_addr(DDR_addr),
        .DDR_ba(DDR_ba),
        .DDR_cas_n(DDR_cas_n),
        .DDR_ck_n(DDR_ck_n),
        .DDR_ck_p(DDR_ck_p),
        .DDR_cke(DDR_cke),
        .DDR_cs_n(DDR_cs_n),
        .DDR_dm(DDR_dm),
        .DDR_dq(DDR_dq),
        .DDR_dqs_n(DDR_dqs_n),
        .DDR_dqs_p(DDR_dqs_p),
        .DDR_odt(DDR_odt),
        .DDR_ras_n(DDR_ras_n),
        .DDR_reset_n(DDR_reset_n),
        .DDR_we_n(DDR_we_n),
        .FIXED_IO_ddr_vrn(FIXED_IO_ddr_vrn),
        .FIXED_IO_ddr_vrp(FIXED_IO_ddr_vrp),
        .FIXED_IO_mio(FIXED_IO_mio),
        .FIXED_IO_ps_clk(FIXED_IO_ps_clk),
        .FIXED_IO_ps_porb(FIXED_IO_ps_porb),
        .FIXED_IO_ps_srstb(FIXED_IO_ps_srstb),
        .ps_ad5270_cfg_val_0(ps_ad5270_cfg_val_0),
        .ps_ad5270_cfg_valid_0(ps_ad5270_cfg_valid_0),
        .ps_ad5270_mode_0(ps_ad5270_mode_0),
        .ps_adc_data_mode_0(ps_adc_data_mode_0),
        .ps_adc_period_0(ps_adc_period_0),
        .ps_adc_run_0(ps_adc_run_0),
        .ps_ctrl_enable_0(ps_ctrl_enable_0),
        .ps_dsp_use_sim_0(ps_dsp_use_sim_0),
        .ps_sonar_tx_en_0(ps_sonar_tx_en_0),
        .status_abs_sample_0(status_abs_sample_0),
        .status_tx_seq_0(status_tx_seq_0),
        .sys_clk(sys_clk),
        .tvg_ram_waddr_0(tvg_ram_waddr_0),
        .tvg_ram_wdata_0(tvg_ram_wdata_0),
        .tvg_ram_we_0(tvg_ram_we_0));
endmodule
