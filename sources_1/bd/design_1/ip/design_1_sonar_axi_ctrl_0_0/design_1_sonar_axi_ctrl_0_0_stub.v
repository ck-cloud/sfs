// Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
// Date        : Mon Nov  2 10:35:46 2026
// Host        : t68XM running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode synth_stub
//               C:/Users/ck/Desktop/personl/fpag_word/zynq_ad4000_v16/zynq_ad4000_v1.srcs/sources_1/bd/design_1/ip/design_1_sonar_axi_ctrl_0_0/design_1_sonar_axi_ctrl_0_0_stub.v
// Design      : design_1_sonar_axi_ctrl_0_0
// Purpose     : Stub declaration of top-level module interface
// Device      : xc7z010clg400-2
// --------------------------------------------------------------------------------

// This empty module with port declaration file causes synthesis tools to infer a black box for IP.
// The synthesis directives are for Synopsys Synplify support to prevent IO buffer insertion.
// Please paste the declaration into a Verilog source file or add the file as an additional source.
(* X_CORE_INFO = "sonar_axi_ctrl,Vivado 2018.3" *)
module design_1_sonar_axi_ctrl_0_0(S_AXI_ACLK, S_AXI_ARESETN, S_AXI_AWADDR, 
  S_AXI_AWVALID, S_AXI_AWREADY, S_AXI_WDATA, S_AXI_WSTRB, S_AXI_WVALID, S_AXI_WREADY, 
  S_AXI_BRESP, S_AXI_BVALID, S_AXI_BREADY, S_AXI_ARADDR, S_AXI_ARVALID, S_AXI_ARREADY, 
  S_AXI_RDATA, S_AXI_RRESP, S_AXI_RVALID, S_AXI_RREADY, ps_ctrl_enable, ps_adc_run, 
  ps_sonar_tx_en, ps_dsp_use_sim, ps_adc_data_mode, ps_ad5270_mode, ps_adc_period, 
  ps_ad5270_cfg_valid, ps_ad5270_cfg_val, tvg_ram_we, tvg_ram_waddr, tvg_ram_wdata, 
  status_tx_seq, status_abs_sample)
/* synthesis syn_black_box black_box_pad_pin="S_AXI_ACLK,S_AXI_ARESETN,S_AXI_AWADDR[4:0],S_AXI_AWVALID,S_AXI_AWREADY,S_AXI_WDATA[31:0],S_AXI_WSTRB[3:0],S_AXI_WVALID,S_AXI_WREADY,S_AXI_BRESP[1:0],S_AXI_BVALID,S_AXI_BREADY,S_AXI_ARADDR[4:0],S_AXI_ARVALID,S_AXI_ARREADY,S_AXI_RDATA[31:0],S_AXI_RRESP[1:0],S_AXI_RVALID,S_AXI_RREADY,ps_ctrl_enable,ps_adc_run,ps_sonar_tx_en,ps_dsp_use_sim,ps_adc_data_mode[1:0],ps_ad5270_mode,ps_adc_period[15:0],ps_ad5270_cfg_valid,ps_ad5270_cfg_val[9:0],tvg_ram_we,tvg_ram_waddr[11:0],tvg_ram_wdata[9:0],status_tx_seq[31:0],status_abs_sample[31:0]" */;
  input S_AXI_ACLK;
  input S_AXI_ARESETN;
  input [4:0]S_AXI_AWADDR;
  input S_AXI_AWVALID;
  output S_AXI_AWREADY;
  input [31:0]S_AXI_WDATA;
  input [3:0]S_AXI_WSTRB;
  input S_AXI_WVALID;
  output S_AXI_WREADY;
  output [1:0]S_AXI_BRESP;
  output S_AXI_BVALID;
  input S_AXI_BREADY;
  input [4:0]S_AXI_ARADDR;
  input S_AXI_ARVALID;
  output S_AXI_ARREADY;
  output [31:0]S_AXI_RDATA;
  output [1:0]S_AXI_RRESP;
  output S_AXI_RVALID;
  input S_AXI_RREADY;
  output ps_ctrl_enable;
  output ps_adc_run;
  output ps_sonar_tx_en;
  output ps_dsp_use_sim;
  output [1:0]ps_adc_data_mode;
  output ps_ad5270_mode;
  output [15:0]ps_adc_period;
  output ps_ad5270_cfg_valid;
  output [9:0]ps_ad5270_cfg_val;
  output tvg_ram_we;
  output [11:0]tvg_ram_waddr;
  output [9:0]tvg_ram_wdata;
  input [31:0]status_tx_seq;
  input [31:0]status_abs_sample;
endmodule
