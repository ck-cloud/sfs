// Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
// Date        : Mon Nov  2 10:35:46 2026
// Host        : t68XM running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               C:/Users/ck/Desktop/personl/fpag_word/zynq_ad4000_v16/zynq_ad4000_v1.srcs/sources_1/bd/design_1/ip/design_1_sonar_axi_ctrl_0_0/design_1_sonar_axi_ctrl_0_0_sim_netlist.v
// Design      : design_1_sonar_axi_ctrl_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z010clg400-2
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "design_1_sonar_axi_ctrl_0_0,sonar_axi_ctrl,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "sonar_axi_ctrl,Vivado 2018.3" *) 
(* NotValidForBitStream *)
module design_1_sonar_axi_ctrl_0_0
   (S_AXI_ACLK,
    S_AXI_ARESETN,
    S_AXI_AWADDR,
    S_AXI_AWVALID,
    S_AXI_AWREADY,
    S_AXI_WDATA,
    S_AXI_WSTRB,
    S_AXI_WVALID,
    S_AXI_WREADY,
    S_AXI_BRESP,
    S_AXI_BVALID,
    S_AXI_BREADY,
    S_AXI_ARADDR,
    S_AXI_ARVALID,
    S_AXI_ARREADY,
    S_AXI_RDATA,
    S_AXI_RRESP,
    S_AXI_RVALID,
    S_AXI_RREADY,
    ps_ctrl_enable,
    ps_adc_run,
    ps_sonar_tx_en,
    ps_dsp_use_sim,
    ps_adc_data_mode,
    ps_ad5270_mode,
    ps_adc_period,
    ps_ad5270_cfg_valid,
    ps_ad5270_cfg_val,
    tvg_ram_we,
    tvg_ram_waddr,
    tvg_ram_wdata,
    status_tx_seq,
    status_abs_sample);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 S_AXI_ACLK CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI_ACLK, ASSOCIATED_BUSIF S_AXI, ASSOCIATED_RESET S_AXI_ARESETN, FREQ_HZ 100000000, PHASE 0.000, CLK_DOMAIN design_1_sys_clk, INSERT_VIP 0" *) input S_AXI_ACLK;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 S_AXI_ARESETN RST" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI_ARESETN, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input S_AXI_ARESETN;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI AWADDR" *) input [4:0]S_AXI_AWADDR;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI AWVALID" *) input S_AXI_AWVALID;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI AWREADY" *) output S_AXI_AWREADY;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI WDATA" *) input [31:0]S_AXI_WDATA;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI WSTRB" *) input [3:0]S_AXI_WSTRB;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI WVALID" *) input S_AXI_WVALID;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI WREADY" *) output S_AXI_WREADY;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI BRESP" *) output [1:0]S_AXI_BRESP;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI BVALID" *) output S_AXI_BVALID;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI BREADY" *) input S_AXI_BREADY;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI ARADDR" *) input [4:0]S_AXI_ARADDR;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI ARVALID" *) input S_AXI_ARVALID;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI ARREADY" *) output S_AXI_ARREADY;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI RDATA" *) output [31:0]S_AXI_RDATA;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI RRESP" *) output [1:0]S_AXI_RRESP;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI RVALID" *) output S_AXI_RVALID;
  (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 S_AXI RREADY" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME S_AXI, DATA_WIDTH 32, PROTOCOL AXI4LITE, FREQ_HZ 100000000, ID_WIDTH 0, ADDR_WIDTH 5, AWUSER_WIDTH 0, ARUSER_WIDTH 0, WUSER_WIDTH 0, RUSER_WIDTH 0, BUSER_WIDTH 0, READ_WRITE_MODE READ_WRITE, HAS_BURST 0, HAS_LOCK 0, HAS_PROT 0, HAS_CACHE 0, HAS_QOS 0, HAS_REGION 0, HAS_WSTRB 1, HAS_BRESP 1, HAS_RRESP 1, SUPPORTS_NARROW_BURST 0, NUM_READ_OUTSTANDING 1, NUM_WRITE_OUTSTANDING 1, MAX_BURST_LENGTH 1, PHASE 0.000, CLK_DOMAIN design_1_sys_clk, NUM_READ_THREADS 4, NUM_WRITE_THREADS 4, RUSER_BITS_PER_BYTE 0, WUSER_BITS_PER_BYTE 0, INSERT_VIP 0" *) input S_AXI_RREADY;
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

  wire \<const0> ;
  wire S_AXI_ACLK;
  wire [4:0]S_AXI_ARADDR;
  wire S_AXI_ARESETN;
  wire S_AXI_ARREADY;
  wire S_AXI_ARVALID;
  wire [4:0]S_AXI_AWADDR;
  wire S_AXI_AWREADY;
  wire S_AXI_AWVALID;
  wire S_AXI_BREADY;
  wire S_AXI_BVALID;
  wire [31:0]S_AXI_RDATA;
  wire S_AXI_RREADY;
  wire S_AXI_RVALID;
  wire [31:0]S_AXI_WDATA;
  wire S_AXI_WREADY;
  wire [3:0]S_AXI_WSTRB;
  wire S_AXI_WVALID;
  wire [9:0]ps_ad5270_cfg_val;
  wire ps_ad5270_cfg_valid;
  wire ps_ad5270_mode;
  wire [1:0]ps_adc_data_mode;
  wire [15:0]ps_adc_period;
  wire ps_adc_run;
  wire ps_ctrl_enable;
  wire ps_dsp_use_sim;
  wire ps_sonar_tx_en;
  wire [31:0]status_abs_sample;
  wire [31:0]status_tx_seq;
  wire [11:0]tvg_ram_waddr;
  wire [9:0]tvg_ram_wdata;
  wire tvg_ram_we;

  assign S_AXI_BRESP[1] = \<const0> ;
  assign S_AXI_BRESP[0] = \<const0> ;
  assign S_AXI_RRESP[1] = \<const0> ;
  assign S_AXI_RRESP[0] = \<const0> ;
  GND GND
       (.G(\<const0> ));
  design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl inst
       (.Q({ps_ad5270_mode,ps_adc_data_mode,ps_dsp_use_sim,ps_sonar_tx_en,ps_adc_run,ps_ctrl_enable}),
        .S_AXI_ACLK(S_AXI_ACLK),
        .S_AXI_ARADDR(S_AXI_ARADDR[4:2]),
        .S_AXI_ARESETN(S_AXI_ARESETN),
        .S_AXI_ARREADY(S_AXI_ARREADY),
        .S_AXI_ARVALID(S_AXI_ARVALID),
        .S_AXI_AWADDR(S_AXI_AWADDR[4:2]),
        .S_AXI_AWREADY(S_AXI_AWREADY),
        .S_AXI_AWVALID(S_AXI_AWVALID),
        .S_AXI_BREADY(S_AXI_BREADY),
        .S_AXI_RDATA(S_AXI_RDATA),
        .S_AXI_RREADY(S_AXI_RREADY),
        .S_AXI_WDATA(S_AXI_WDATA),
        .S_AXI_WREADY(S_AXI_WREADY),
        .S_AXI_WSTRB(S_AXI_WSTRB),
        .S_AXI_WVALID(S_AXI_WVALID),
        .axi_bvalid_reg_0(S_AXI_BVALID),
        .axi_rvalid_reg_0(S_AXI_RVALID),
        .ps_ad5270_cfg_val(ps_ad5270_cfg_val),
        .ps_ad5270_cfg_valid(ps_ad5270_cfg_valid),
        .ps_adc_period(ps_adc_period),
        .\slv_reg3_reg[27]_0 ({tvg_ram_waddr,tvg_ram_wdata}),
        .status_abs_sample(status_abs_sample),
        .status_tx_seq(status_tx_seq),
        .tvg_ram_we(tvg_ram_we));
endmodule

(* ORIG_REF_NAME = "sonar_axi_ctrl" *) 
module design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl
   (axi_rvalid_reg_0,
    axi_bvalid_reg_0,
    Q,
    ps_adc_period,
    ps_ad5270_cfg_val,
    \slv_reg3_reg[27]_0 ,
    S_AXI_RDATA,
    S_AXI_AWREADY,
    S_AXI_WREADY,
    S_AXI_ARREADY,
    ps_ad5270_cfg_valid,
    tvg_ram_we,
    S_AXI_ARVALID,
    S_AXI_AWVALID,
    S_AXI_AWADDR,
    S_AXI_ARESETN,
    S_AXI_ACLK,
    S_AXI_WSTRB,
    S_AXI_WDATA,
    S_AXI_ARADDR,
    status_abs_sample,
    status_tx_seq,
    S_AXI_WVALID,
    S_AXI_BREADY,
    S_AXI_RREADY);
  output axi_rvalid_reg_0;
  output axi_bvalid_reg_0;
  output [6:0]Q;
  output [15:0]ps_adc_period;
  output [9:0]ps_ad5270_cfg_val;
  output [21:0]\slv_reg3_reg[27]_0 ;
  output [31:0]S_AXI_RDATA;
  output S_AXI_AWREADY;
  output S_AXI_WREADY;
  output S_AXI_ARREADY;
  output ps_ad5270_cfg_valid;
  output tvg_ram_we;
  input S_AXI_ARVALID;
  input S_AXI_AWVALID;
  input [2:0]S_AXI_AWADDR;
  input S_AXI_ARESETN;
  input S_AXI_ACLK;
  input [3:0]S_AXI_WSTRB;
  input [31:0]S_AXI_WDATA;
  input [2:0]S_AXI_ARADDR;
  input [31:0]status_abs_sample;
  input [31:0]status_tx_seq;
  input S_AXI_WVALID;
  input S_AXI_BREADY;
  input S_AXI_RREADY;

  wire [6:0]Q;
  wire S_AXI_ACLK;
  wire [2:0]S_AXI_ARADDR;
  wire S_AXI_ARESETN;
  wire S_AXI_ARREADY;
  wire S_AXI_ARVALID;
  wire [2:0]S_AXI_AWADDR;
  wire S_AXI_AWREADY;
  wire S_AXI_AWVALID;
  wire S_AXI_BREADY;
  wire [31:0]S_AXI_RDATA;
  wire S_AXI_RREADY;
  wire [31:0]S_AXI_WDATA;
  wire S_AXI_WREADY;
  wire [3:0]S_AXI_WSTRB;
  wire S_AXI_WVALID;
  wire aw_pending;
  wire aw_pending_i_1_n_0;
  wire [4:2]awaddr_hold;
  wire \awaddr_hold[2]_i_1_n_0 ;
  wire \awaddr_hold[3]_i_1_n_0 ;
  wire \awaddr_hold[4]_i_1_n_0 ;
  wire axi_bvalid_i_1_n_0;
  wire axi_bvalid_reg_0;
  wire \axi_rdata[0]_i_2_n_0 ;
  wire \axi_rdata[10]_i_2_n_0 ;
  wire \axi_rdata[11]_i_2_n_0 ;
  wire \axi_rdata[12]_i_2_n_0 ;
  wire \axi_rdata[13]_i_2_n_0 ;
  wire \axi_rdata[14]_i_2_n_0 ;
  wire \axi_rdata[15]_i_2_n_0 ;
  wire \axi_rdata[16]_i_2_n_0 ;
  wire \axi_rdata[17]_i_2_n_0 ;
  wire \axi_rdata[18]_i_2_n_0 ;
  wire \axi_rdata[19]_i_2_n_0 ;
  wire \axi_rdata[1]_i_2_n_0 ;
  wire \axi_rdata[20]_i_2_n_0 ;
  wire \axi_rdata[21]_i_2_n_0 ;
  wire \axi_rdata[22]_i_2_n_0 ;
  wire \axi_rdata[23]_i_2_n_0 ;
  wire \axi_rdata[24]_i_2_n_0 ;
  wire \axi_rdata[25]_i_2_n_0 ;
  wire \axi_rdata[26]_i_2_n_0 ;
  wire \axi_rdata[27]_i_2_n_0 ;
  wire \axi_rdata[28]_i_2_n_0 ;
  wire \axi_rdata[29]_i_2_n_0 ;
  wire \axi_rdata[2]_i_2_n_0 ;
  wire \axi_rdata[30]_i_2_n_0 ;
  wire \axi_rdata[31]_i_2_n_0 ;
  wire \axi_rdata[31]_i_4_n_0 ;
  wire \axi_rdata[3]_i_2_n_0 ;
  wire \axi_rdata[4]_i_2_n_0 ;
  wire \axi_rdata[5]_i_2_n_0 ;
  wire \axi_rdata[6]_i_2_n_0 ;
  wire \axi_rdata[7]_i_2_n_0 ;
  wire \axi_rdata[8]_i_2_n_0 ;
  wire \axi_rdata[9]_i_2_n_0 ;
  wire [31:0]axi_rdata__0;
  wire axi_rvalid_i_1_n_0;
  wire axi_rvalid_reg_0;
  wire p_0_in;
  wire p_0_in1_in;
  wire [2:0]p_0_in_0;
  wire [31:0]p_1_in;
  wire p_1_in2_in;
  wire p_1_in_1;
  wire p_4_out;
  wire p_6_out;
  wire [9:0]ps_ad5270_cfg_val;
  wire ps_ad5270_cfg_valid;
  wire ps_ad5270_cfg_valid_i_1_n_0;
  wire ps_ad5270_cfg_valid_i_3_n_0;
  wire [15:0]ps_adc_period;
  wire \slv_reg0[0]_i_2_n_0 ;
  wire \slv_reg0[1]_i_1_n_0 ;
  wire \slv_reg0[28]_i_1_n_0 ;
  wire \slv_reg0[29]_i_1_n_0 ;
  wire \slv_reg0[2]_i_1_n_0 ;
  wire \slv_reg0[30]_i_1_n_0 ;
  wire \slv_reg0[31]_i_2_n_0 ;
  wire \slv_reg0[3]_i_1_n_0 ;
  wire \slv_reg0[4]_i_1_n_0 ;
  wire \slv_reg0[5]_i_1_n_0 ;
  wire \slv_reg0[6]_i_1_n_0 ;
  wire \slv_reg0_reg_n_0_[10] ;
  wire \slv_reg0_reg_n_0_[11] ;
  wire \slv_reg0_reg_n_0_[12] ;
  wire \slv_reg0_reg_n_0_[13] ;
  wire \slv_reg0_reg_n_0_[14] ;
  wire \slv_reg0_reg_n_0_[15] ;
  wire \slv_reg0_reg_n_0_[16] ;
  wire \slv_reg0_reg_n_0_[17] ;
  wire \slv_reg0_reg_n_0_[18] ;
  wire \slv_reg0_reg_n_0_[19] ;
  wire \slv_reg0_reg_n_0_[20] ;
  wire \slv_reg0_reg_n_0_[21] ;
  wire \slv_reg0_reg_n_0_[22] ;
  wire \slv_reg0_reg_n_0_[23] ;
  wire \slv_reg0_reg_n_0_[24] ;
  wire \slv_reg0_reg_n_0_[25] ;
  wire \slv_reg0_reg_n_0_[26] ;
  wire \slv_reg0_reg_n_0_[27] ;
  wire \slv_reg0_reg_n_0_[28] ;
  wire \slv_reg0_reg_n_0_[29] ;
  wire \slv_reg0_reg_n_0_[30] ;
  wire \slv_reg0_reg_n_0_[31] ;
  wire \slv_reg0_reg_n_0_[7] ;
  wire \slv_reg0_reg_n_0_[8] ;
  wire \slv_reg0_reg_n_0_[9] ;
  wire [31:16]slv_reg1;
  wire \slv_reg1[10]_i_1_n_0 ;
  wire \slv_reg1[11]_i_1_n_0 ;
  wire \slv_reg1[12]_i_1_n_0 ;
  wire \slv_reg1[13]_i_1_n_0 ;
  wire \slv_reg1[14]_i_1_n_0 ;
  wire \slv_reg1[15]_i_1_n_0 ;
  wire \slv_reg1[15]_i_2_n_0 ;
  wire \slv_reg1[23]_i_1_n_0 ;
  wire \slv_reg1[31]_i_1_n_0 ;
  wire \slv_reg1[7]_i_1_n_0 ;
  wire \slv_reg1[7]_i_2_n_0 ;
  wire \slv_reg1[8]_i_1_n_0 ;
  wire \slv_reg1[9]_i_1_n_0 ;
  wire [31:10]slv_reg2;
  wire \slv_reg2[23]_i_1_n_0 ;
  wire \slv_reg2[31]_i_1_n_0 ;
  wire \slv_reg2[7]_i_1_n_0 ;
  wire \slv_reg2[9]_i_1_n_0 ;
  wire \slv_reg3[17]_i_1_n_0 ;
  wire \slv_reg3[18]_i_1_n_0 ;
  wire \slv_reg3[19]_i_1_n_0 ;
  wire \slv_reg3[20]_i_1_n_0 ;
  wire \slv_reg3[21]_i_1_n_0 ;
  wire \slv_reg3[22]_i_1_n_0 ;
  wire \slv_reg3[23]_i_1_n_0 ;
  wire \slv_reg3[23]_i_2_n_0 ;
  wire \slv_reg3[24]_i_1_n_0 ;
  wire \slv_reg3[25]_i_1_n_0 ;
  wire \slv_reg3[26]_i_1_n_0 ;
  wire \slv_reg3[27]_i_1_n_0 ;
  wire \slv_reg3[27]_i_2_n_0 ;
  wire \slv_reg3[7]_i_1_n_0 ;
  wire \slv_reg3[9]_i_1_n_0 ;
  wire [21:0]\slv_reg3_reg[27]_0 ;
  wire \slv_reg3_reg_n_0_[10] ;
  wire \slv_reg3_reg_n_0_[11] ;
  wire \slv_reg3_reg_n_0_[12] ;
  wire \slv_reg3_reg_n_0_[13] ;
  wire \slv_reg3_reg_n_0_[14] ;
  wire \slv_reg3_reg_n_0_[15] ;
  wire \slv_reg3_reg_n_0_[28] ;
  wire \slv_reg3_reg_n_0_[29] ;
  wire \slv_reg3_reg_n_0_[30] ;
  wire \slv_reg3_reg_n_0_[31] ;
  wire [31:0]status_abs_sample;
  wire [31:0]status_tx_seq;
  wire tvg_ram_we;
  wire tvg_ram_we_i_1_n_0;
  wire w_hs;
  wire w_pending_i_1_n_0;
  wire w_pending_reg_n_0;
  wire [31:0]wdata_hold;
  wire wr_fire;
  wire [3:0]wstrb_hold;

  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT1 #(
    .INIT(2'h1)) 
    S_AXI_ARREADY_INST_0
       (.I0(axi_rvalid_reg_0),
        .O(S_AXI_ARREADY));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT2 #(
    .INIT(4'h1)) 
    S_AXI_AWREADY_INST_0
       (.I0(aw_pending),
        .I1(axi_bvalid_reg_0),
        .O(S_AXI_AWREADY));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT2 #(
    .INIT(4'h1)) 
    S_AXI_WREADY_INST_0
       (.I0(w_pending_reg_n_0),
        .I1(axi_bvalid_reg_0),
        .O(S_AXI_WREADY));
  LUT6 #(
    .INIT(64'h880088008800AA20)) 
    aw_pending_i_1
       (.I0(S_AXI_ARESETN),
        .I1(axi_bvalid_reg_0),
        .I2(S_AXI_AWVALID),
        .I3(aw_pending),
        .I4(w_pending_reg_n_0),
        .I5(S_AXI_WVALID),
        .O(aw_pending_i_1_n_0));
  FDRE aw_pending_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(aw_pending_i_1_n_0),
        .Q(aw_pending),
        .R(1'b0));
  LUT6 #(
    .INIT(64'hAABAAA8A00000000)) 
    \awaddr_hold[2]_i_1 
       (.I0(awaddr_hold[2]),
        .I1(aw_pending),
        .I2(S_AXI_AWVALID),
        .I3(axi_bvalid_reg_0),
        .I4(S_AXI_AWADDR[0]),
        .I5(S_AXI_ARESETN),
        .O(\awaddr_hold[2]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hAABAAA8A00000000)) 
    \awaddr_hold[3]_i_1 
       (.I0(awaddr_hold[3]),
        .I1(aw_pending),
        .I2(S_AXI_AWVALID),
        .I3(axi_bvalid_reg_0),
        .I4(S_AXI_AWADDR[1]),
        .I5(S_AXI_ARESETN),
        .O(\awaddr_hold[3]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hAABAAA8A00000000)) 
    \awaddr_hold[4]_i_1 
       (.I0(awaddr_hold[4]),
        .I1(aw_pending),
        .I2(S_AXI_AWVALID),
        .I3(axi_bvalid_reg_0),
        .I4(S_AXI_AWADDR[2]),
        .I5(S_AXI_ARESETN),
        .O(\awaddr_hold[4]_i_1_n_0 ));
  FDRE \awaddr_hold_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(\awaddr_hold[2]_i_1_n_0 ),
        .Q(awaddr_hold[2]),
        .R(1'b0));
  FDRE \awaddr_hold_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(\awaddr_hold[3]_i_1_n_0 ),
        .Q(awaddr_hold[3]),
        .R(1'b0));
  FDRE \awaddr_hold_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(\awaddr_hold[4]_i_1_n_0 ),
        .Q(awaddr_hold[4]),
        .R(1'b0));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT4 #(
    .INIT(16'h08C8)) 
    axi_bvalid_i_1
       (.I0(wr_fire),
        .I1(S_AXI_ARESETN),
        .I2(axi_bvalid_reg_0),
        .I3(S_AXI_BREADY),
        .O(axi_bvalid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'h54545400)) 
    axi_bvalid_i_2
       (.I0(axi_bvalid_reg_0),
        .I1(S_AXI_AWVALID),
        .I2(aw_pending),
        .I3(w_pending_reg_n_0),
        .I4(S_AXI_WVALID),
        .O(wr_fire));
  FDRE axi_bvalid_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(axi_bvalid_i_1_n_0),
        .Q(axi_bvalid_reg_0),
        .R(1'b0));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[0]_i_1 
       (.I0(\axi_rdata[0]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[0]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[0]),
        .O(axi_rdata__0[0]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[0]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [0]),
        .I1(ps_ad5270_cfg_val[0]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[0]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[0]),
        .O(\axi_rdata[0]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[10]_i_1 
       (.I0(\axi_rdata[10]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[10]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[10]),
        .O(axi_rdata__0[10]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[10]_i_2 
       (.I0(\slv_reg3_reg_n_0_[10] ),
        .I1(slv_reg2[10]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[10]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[10] ),
        .O(\axi_rdata[10]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[11]_i_1 
       (.I0(\axi_rdata[11]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[11]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[11]),
        .O(axi_rdata__0[11]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[11]_i_2 
       (.I0(\slv_reg3_reg_n_0_[11] ),
        .I1(slv_reg2[11]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[11]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[11] ),
        .O(\axi_rdata[11]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[12]_i_1 
       (.I0(\axi_rdata[12]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[12]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[12]),
        .O(axi_rdata__0[12]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[12]_i_2 
       (.I0(\slv_reg3_reg_n_0_[12] ),
        .I1(slv_reg2[12]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[12]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[12] ),
        .O(\axi_rdata[12]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[13]_i_1 
       (.I0(\axi_rdata[13]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[13]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[13]),
        .O(axi_rdata__0[13]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[13]_i_2 
       (.I0(\slv_reg3_reg_n_0_[13] ),
        .I1(slv_reg2[13]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[13]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[13] ),
        .O(\axi_rdata[13]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[14]_i_1 
       (.I0(\axi_rdata[14]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[14]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[14]),
        .O(axi_rdata__0[14]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[14]_i_2 
       (.I0(\slv_reg3_reg_n_0_[14] ),
        .I1(slv_reg2[14]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[14]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[14] ),
        .O(\axi_rdata[14]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[15]_i_1 
       (.I0(\axi_rdata[15]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[15]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[15]),
        .O(axi_rdata__0[15]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[15]_i_2 
       (.I0(\slv_reg3_reg_n_0_[15] ),
        .I1(slv_reg2[15]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[15]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[15] ),
        .O(\axi_rdata[15]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[16]_i_1 
       (.I0(\axi_rdata[16]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[16]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[16]),
        .O(axi_rdata__0[16]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[16]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [10]),
        .I1(slv_reg2[16]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[16]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[16] ),
        .O(\axi_rdata[16]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[17]_i_1 
       (.I0(\axi_rdata[17]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[17]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[17]),
        .O(axi_rdata__0[17]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[17]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [11]),
        .I1(slv_reg2[17]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[17]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[17] ),
        .O(\axi_rdata[17]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[18]_i_1 
       (.I0(\axi_rdata[18]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[18]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[18]),
        .O(axi_rdata__0[18]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[18]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [12]),
        .I1(slv_reg2[18]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[18]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[18] ),
        .O(\axi_rdata[18]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[19]_i_1 
       (.I0(\axi_rdata[19]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[19]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[19]),
        .O(axi_rdata__0[19]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[19]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [13]),
        .I1(slv_reg2[19]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[19]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[19] ),
        .O(\axi_rdata[19]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[1]_i_1 
       (.I0(\axi_rdata[1]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[1]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[1]),
        .O(axi_rdata__0[1]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[1]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [1]),
        .I1(ps_ad5270_cfg_val[1]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[1]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[1]),
        .O(\axi_rdata[1]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[20]_i_1 
       (.I0(\axi_rdata[20]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[20]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[20]),
        .O(axi_rdata__0[20]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[20]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [14]),
        .I1(slv_reg2[20]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[20]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[20] ),
        .O(\axi_rdata[20]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[21]_i_1 
       (.I0(\axi_rdata[21]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[21]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[21]),
        .O(axi_rdata__0[21]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[21]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [15]),
        .I1(slv_reg2[21]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[21]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[21] ),
        .O(\axi_rdata[21]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[22]_i_1 
       (.I0(\axi_rdata[22]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[22]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[22]),
        .O(axi_rdata__0[22]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[22]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [16]),
        .I1(slv_reg2[22]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[22]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[22] ),
        .O(\axi_rdata[22]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[23]_i_1 
       (.I0(\axi_rdata[23]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[23]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[23]),
        .O(axi_rdata__0[23]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[23]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [17]),
        .I1(slv_reg2[23]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[23]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[23] ),
        .O(\axi_rdata[23]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[24]_i_1 
       (.I0(\axi_rdata[24]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[24]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[24]),
        .O(axi_rdata__0[24]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[24]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [18]),
        .I1(slv_reg2[24]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[24]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[24] ),
        .O(\axi_rdata[24]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[25]_i_1 
       (.I0(\axi_rdata[25]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[25]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[25]),
        .O(axi_rdata__0[25]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[25]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [19]),
        .I1(slv_reg2[25]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[25]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[25] ),
        .O(\axi_rdata[25]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[26]_i_1 
       (.I0(\axi_rdata[26]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[26]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[26]),
        .O(axi_rdata__0[26]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[26]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [20]),
        .I1(slv_reg2[26]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[26]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[26] ),
        .O(\axi_rdata[26]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[27]_i_1 
       (.I0(\axi_rdata[27]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[27]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[27]),
        .O(axi_rdata__0[27]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[27]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [21]),
        .I1(slv_reg2[27]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[27]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[27] ),
        .O(\axi_rdata[27]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[28]_i_1 
       (.I0(\axi_rdata[28]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[28]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[28]),
        .O(axi_rdata__0[28]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[28]_i_2 
       (.I0(\slv_reg3_reg_n_0_[28] ),
        .I1(slv_reg2[28]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[28]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[28] ),
        .O(\axi_rdata[28]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[29]_i_1 
       (.I0(\axi_rdata[29]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[29]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[29]),
        .O(axi_rdata__0[29]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[29]_i_2 
       (.I0(\slv_reg3_reg_n_0_[29] ),
        .I1(slv_reg2[29]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[29]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[29] ),
        .O(\axi_rdata[29]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[2]_i_1 
       (.I0(\axi_rdata[2]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[2]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[2]),
        .O(axi_rdata__0[2]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[2]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [2]),
        .I1(ps_ad5270_cfg_val[2]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[2]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[2]),
        .O(\axi_rdata[2]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[30]_i_1 
       (.I0(\axi_rdata[30]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[30]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[30]),
        .O(axi_rdata__0[30]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[30]_i_2 
       (.I0(\slv_reg3_reg_n_0_[30] ),
        .I1(slv_reg2[30]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[30]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[30] ),
        .O(\axi_rdata[30]_i_2_n_0 ));
  LUT1 #(
    .INIT(2'h1)) 
    \axi_rdata[31]_i_1 
       (.I0(S_AXI_ARESETN),
        .O(p_0_in));
  LUT2 #(
    .INIT(4'h2)) 
    \axi_rdata[31]_i_2 
       (.I0(S_AXI_ARVALID),
        .I1(axi_rvalid_reg_0),
        .O(\axi_rdata[31]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[31]_i_3 
       (.I0(\axi_rdata[31]_i_4_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[31]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[31]),
        .O(axi_rdata__0[31]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[31]_i_4 
       (.I0(\slv_reg3_reg_n_0_[31] ),
        .I1(slv_reg2[31]),
        .I2(S_AXI_ARADDR[1]),
        .I3(slv_reg1[31]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[31] ),
        .O(\axi_rdata[31]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[3]_i_1 
       (.I0(\axi_rdata[3]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[3]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[3]),
        .O(axi_rdata__0[3]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[3]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [3]),
        .I1(ps_ad5270_cfg_val[3]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[3]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[3]),
        .O(\axi_rdata[3]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[4]_i_1 
       (.I0(\axi_rdata[4]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[4]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[4]),
        .O(axi_rdata__0[4]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[4]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [4]),
        .I1(ps_ad5270_cfg_val[4]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[4]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[4]),
        .O(\axi_rdata[4]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[5]_i_1 
       (.I0(\axi_rdata[5]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[5]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[5]),
        .O(axi_rdata__0[5]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[5]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [5]),
        .I1(ps_ad5270_cfg_val[5]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[5]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[5]),
        .O(\axi_rdata[5]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[6]_i_1 
       (.I0(\axi_rdata[6]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[6]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[6]),
        .O(axi_rdata__0[6]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[6]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [6]),
        .I1(ps_ad5270_cfg_val[6]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[6]),
        .I4(S_AXI_ARADDR[0]),
        .I5(Q[6]),
        .O(\axi_rdata[6]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[7]_i_1 
       (.I0(\axi_rdata[7]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[7]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[7]),
        .O(axi_rdata__0[7]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[7]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [7]),
        .I1(ps_ad5270_cfg_val[7]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[7]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[7] ),
        .O(\axi_rdata[7]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h3A0A3A3A3A0A0A0A)) 
    \axi_rdata[8]_i_1 
       (.I0(\axi_rdata[8]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[8]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[8]),
        .O(axi_rdata__0[8]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[8]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [8]),
        .I1(ps_ad5270_cfg_val[8]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[8]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[8] ),
        .O(\axi_rdata[8]_i_2_n_0 ));
  LUT6 #(
    .INIT(64'hFACAFAFAFACACACA)) 
    \axi_rdata[9]_i_1 
       (.I0(\axi_rdata[9]_i_2_n_0 ),
        .I1(S_AXI_ARADDR[1]),
        .I2(S_AXI_ARADDR[2]),
        .I3(status_abs_sample[9]),
        .I4(S_AXI_ARADDR[0]),
        .I5(status_tx_seq[9]),
        .O(axi_rdata__0[9]));
  LUT6 #(
    .INIT(64'hAFA0CFCFAFA0C0C0)) 
    \axi_rdata[9]_i_2 
       (.I0(\slv_reg3_reg[27]_0 [9]),
        .I1(ps_ad5270_cfg_val[9]),
        .I2(S_AXI_ARADDR[1]),
        .I3(ps_adc_period[9]),
        .I4(S_AXI_ARADDR[0]),
        .I5(\slv_reg0_reg_n_0_[9] ),
        .O(\axi_rdata[9]_i_2_n_0 ));
  FDRE \axi_rdata_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[0]),
        .Q(S_AXI_RDATA[0]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[10]),
        .Q(S_AXI_RDATA[10]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[11]),
        .Q(S_AXI_RDATA[11]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[12]),
        .Q(S_AXI_RDATA[12]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[13]),
        .Q(S_AXI_RDATA[13]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[14]),
        .Q(S_AXI_RDATA[14]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[15]),
        .Q(S_AXI_RDATA[15]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[16]),
        .Q(S_AXI_RDATA[16]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[17]),
        .Q(S_AXI_RDATA[17]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[18]),
        .Q(S_AXI_RDATA[18]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[19]),
        .Q(S_AXI_RDATA[19]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[1]),
        .Q(S_AXI_RDATA[1]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[20]),
        .Q(S_AXI_RDATA[20]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[21]),
        .Q(S_AXI_RDATA[21]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[22]),
        .Q(S_AXI_RDATA[22]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[23]),
        .Q(S_AXI_RDATA[23]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[24]),
        .Q(S_AXI_RDATA[24]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[25]),
        .Q(S_AXI_RDATA[25]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[26]),
        .Q(S_AXI_RDATA[26]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[27]),
        .Q(S_AXI_RDATA[27]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[28]),
        .Q(S_AXI_RDATA[28]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[29]),
        .Q(S_AXI_RDATA[29]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[2]),
        .Q(S_AXI_RDATA[2]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[30]),
        .Q(S_AXI_RDATA[30]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[31]),
        .Q(S_AXI_RDATA[31]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[3]),
        .Q(S_AXI_RDATA[3]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[4]),
        .Q(S_AXI_RDATA[4]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[5]),
        .Q(S_AXI_RDATA[5]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[6]),
        .Q(S_AXI_RDATA[6]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[7]),
        .Q(S_AXI_RDATA[7]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[8]),
        .Q(S_AXI_RDATA[8]),
        .R(p_0_in));
  FDRE \axi_rdata_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(\axi_rdata[31]_i_2_n_0 ),
        .D(axi_rdata__0[9]),
        .Q(S_AXI_RDATA[9]),
        .R(p_0_in));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT4 #(
    .INIT(16'h7200)) 
    axi_rvalid_i_1
       (.I0(axi_rvalid_reg_0),
        .I1(S_AXI_RREADY),
        .I2(S_AXI_ARVALID),
        .I3(S_AXI_ARESETN),
        .O(axi_rvalid_i_1_n_0));
  FDRE axi_rvalid_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(axi_rvalid_i_1_n_0),
        .Q(axi_rvalid_reg_0),
        .R(1'b0));
  LUT6 #(
    .INIT(64'h0000000000000800)) 
    ps_ad5270_cfg_valid_i_1
       (.I0(p_1_in2_in),
        .I1(p_0_in1_in),
        .I2(p_0_in_0[0]),
        .I3(p_0_in_0[1]),
        .I4(p_0_in_0[2]),
        .I5(ps_ad5270_cfg_valid_i_3_n_0),
        .O(ps_ad5270_cfg_valid_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair19" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    ps_ad5270_cfg_valid_i_2
       (.I0(wstrb_hold[2]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WSTRB[2]),
        .O(p_1_in2_in));
  LUT6 #(
    .INIT(64'hFFFFFFFF575757FF)) 
    ps_ad5270_cfg_valid_i_3
       (.I0(S_AXI_ARESETN),
        .I1(S_AXI_WVALID),
        .I2(w_pending_reg_n_0),
        .I3(aw_pending),
        .I4(S_AXI_AWVALID),
        .I5(axi_bvalid_reg_0),
        .O(ps_ad5270_cfg_valid_i_3_n_0));
  FDRE ps_ad5270_cfg_valid_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(ps_ad5270_cfg_valid_i_1_n_0),
        .Q(ps_ad5270_cfg_valid),
        .R(1'b0));
  LUT5 #(
    .INIT(32'h00100000)) 
    \slv_reg0[0]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_6_out),
        .O(p_1_in[0]));
  (* SOFT_HLUTNM = "soft_lutpair18" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[0]_i_2 
       (.I0(wdata_hold[0]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[0]),
        .O(\slv_reg0[0]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair20" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[0]_i_3 
       (.I0(awaddr_hold[3]),
        .I1(aw_pending),
        .I2(S_AXI_AWADDR[1]),
        .O(p_0_in_0[1]));
  (* SOFT_HLUTNM = "soft_lutpair20" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[0]_i_4 
       (.I0(awaddr_hold[4]),
        .I1(aw_pending),
        .I2(S_AXI_AWADDR[2]),
        .O(p_0_in_0[2]));
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[0]_i_5 
       (.I0(awaddr_hold[2]),
        .I1(aw_pending),
        .I2(S_AXI_AWADDR[0]),
        .O(p_0_in_0[0]));
  (* SOFT_HLUTNM = "soft_lutpair21" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[0]_i_6 
       (.I0(wstrb_hold[0]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WSTRB[0]),
        .O(p_6_out));
  LUT5 #(
    .INIT(32'h00100000)) 
    \slv_reg0[15]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_4_out),
        .O(p_1_in[15]));
  (* SOFT_HLUTNM = "soft_lutpair18" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[1]_i_1 
       (.I0(wdata_hold[1]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[1]),
        .O(\slv_reg0[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \slv_reg0[23]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in2_in),
        .O(p_1_in[23]));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[28]_i_1 
       (.I0(wdata_hold[28]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[28]),
        .O(\slv_reg0[28]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[29]_i_1 
       (.I0(wdata_hold[29]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[29]),
        .O(\slv_reg0[29]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair17" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[2]_i_1 
       (.I0(wdata_hold[2]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[2]),
        .O(\slv_reg0[2]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[30]_i_1 
       (.I0(wdata_hold[30]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[30]),
        .O(\slv_reg0[30]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00100000)) 
    \slv_reg0[31]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in_1),
        .O(p_1_in[31]));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[31]_i_2 
       (.I0(wdata_hold[31]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[31]),
        .O(\slv_reg0[31]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair17" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[3]_i_1 
       (.I0(wdata_hold[3]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[3]),
        .O(\slv_reg0[3]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair16" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[4]_i_1 
       (.I0(wdata_hold[4]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[4]),
        .O(\slv_reg0[4]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair16" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[5]_i_1 
       (.I0(wdata_hold[5]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[5]),
        .O(\slv_reg0[5]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg0[6]_i_1 
       (.I0(wdata_hold[6]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[6]),
        .O(\slv_reg0[6]_i_1_n_0 ));
  FDRE \slv_reg0_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[0]_i_2_n_0 ),
        .Q(Q[0]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[10]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[10] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[11]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[11] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[12]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[12] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[13]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[13] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[14]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[14] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[15]_i_2_n_0 ),
        .Q(\slv_reg0_reg_n_0_[15] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(p_0_in1_in),
        .Q(\slv_reg0_reg_n_0_[16] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[17]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[17] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[18]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[18] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[19]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[19] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[1]_i_1_n_0 ),
        .Q(Q[1]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[20]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[20] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[21]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[21] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[22]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[22] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[23]),
        .D(\slv_reg3[23]_i_2_n_0 ),
        .Q(\slv_reg0_reg_n_0_[23] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg3[24]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[24] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg3[25]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[25] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg3[26]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[26] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg3[27]_i_2_n_0 ),
        .Q(\slv_reg0_reg_n_0_[27] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg0[28]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[28] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg0[29]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[29] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[2]_i_1_n_0 ),
        .Q(Q[2]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg0[30]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[30] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[31]),
        .D(\slv_reg0[31]_i_2_n_0 ),
        .Q(\slv_reg0_reg_n_0_[31] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[3]_i_1_n_0 ),
        .Q(Q[3]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[4]_i_1_n_0 ),
        .Q(Q[4]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[5]_i_1_n_0 ),
        .Q(Q[5]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg0[6]_i_1_n_0 ),
        .Q(Q[6]),
        .R(p_0_in));
  FDRE \slv_reg0_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[0]),
        .D(\slv_reg1[7]_i_2_n_0 ),
        .Q(\slv_reg0_reg_n_0_[7] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[8]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[8] ),
        .R(p_0_in));
  FDRE \slv_reg0_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(p_1_in[15]),
        .D(\slv_reg1[9]_i_1_n_0 ),
        .Q(\slv_reg0_reg_n_0_[9] ),
        .R(p_0_in));
  (* SOFT_HLUTNM = "soft_lutpair13" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[10]_i_1 
       (.I0(wdata_hold[10]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[10]),
        .O(\slv_reg1[10]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair13" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[11]_i_1 
       (.I0(wdata_hold[11]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[11]),
        .O(\slv_reg1[11]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair12" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[12]_i_1 
       (.I0(wdata_hold[12]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[12]),
        .O(\slv_reg1[12]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair12" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[13]_i_1 
       (.I0(wdata_hold[13]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[13]),
        .O(\slv_reg1[13]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair11" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[14]_i_1 
       (.I0(wdata_hold[14]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[14]),
        .O(\slv_reg1[14]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h10000000)) 
    \slv_reg1[15]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_4_out),
        .O(\slv_reg1[15]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair11" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[15]_i_2 
       (.I0(wdata_hold[15]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[15]),
        .O(\slv_reg1[15]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair21" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[15]_i_3 
       (.I0(wstrb_hold[1]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WSTRB[1]),
        .O(p_4_out));
  LUT5 #(
    .INIT(32'h10000000)) 
    \slv_reg1[23]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in2_in),
        .O(\slv_reg1[23]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h10000000)) 
    \slv_reg1[31]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in_1),
        .O(\slv_reg1[31]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h10000000)) 
    \slv_reg1[7]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_6_out),
        .O(\slv_reg1[7]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[7]_i_2 
       (.I0(wdata_hold[7]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[7]),
        .O(\slv_reg1[7]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair14" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[8]_i_1 
       (.I0(wdata_hold[8]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[8]),
        .O(\slv_reg1[8]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair14" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg1[9]_i_1 
       (.I0(wdata_hold[9]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[9]),
        .O(\slv_reg1[9]_i_1_n_0 ));
  FDSE \slv_reg1_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[0]_i_2_n_0 ),
        .Q(ps_adc_period[0]),
        .S(p_0_in));
  FDRE \slv_reg1_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[10]_i_1_n_0 ),
        .Q(ps_adc_period[10]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[11]_i_1_n_0 ),
        .Q(ps_adc_period[11]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[12]_i_1_n_0 ),
        .Q(ps_adc_period[12]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[13]_i_1_n_0 ),
        .Q(ps_adc_period[13]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[14]_i_1_n_0 ),
        .Q(ps_adc_period[14]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[15]_i_2_n_0 ),
        .Q(ps_adc_period[15]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(p_0_in1_in),
        .Q(slv_reg1[16]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[17]_i_1_n_0 ),
        .Q(slv_reg1[17]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[18]_i_1_n_0 ),
        .Q(slv_reg1[18]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[19]_i_1_n_0 ),
        .Q(slv_reg1[19]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[1]_i_1_n_0 ),
        .Q(ps_adc_period[1]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[20]_i_1_n_0 ),
        .Q(slv_reg1[20]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[21]_i_1_n_0 ),
        .Q(slv_reg1[21]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[22]_i_1_n_0 ),
        .Q(slv_reg1[22]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[23]_i_1_n_0 ),
        .D(\slv_reg3[23]_i_2_n_0 ),
        .Q(slv_reg1[23]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg3[24]_i_1_n_0 ),
        .Q(slv_reg1[24]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg3[25]_i_1_n_0 ),
        .Q(slv_reg1[25]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg3[26]_i_1_n_0 ),
        .Q(slv_reg1[26]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg3[27]_i_2_n_0 ),
        .Q(slv_reg1[27]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg0[28]_i_1_n_0 ),
        .Q(slv_reg1[28]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg0[29]_i_1_n_0 ),
        .Q(slv_reg1[29]),
        .R(p_0_in));
  FDSE \slv_reg1_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[2]_i_1_n_0 ),
        .Q(ps_adc_period[2]),
        .S(p_0_in));
  FDRE \slv_reg1_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg0[30]_i_1_n_0 ),
        .Q(slv_reg1[30]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[31]_i_1_n_0 ),
        .D(\slv_reg0[31]_i_2_n_0 ),
        .Q(slv_reg1[31]),
        .R(p_0_in));
  FDSE \slv_reg1_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[3]_i_1_n_0 ),
        .Q(ps_adc_period[3]),
        .S(p_0_in));
  FDSE \slv_reg1_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[4]_i_1_n_0 ),
        .Q(ps_adc_period[4]),
        .S(p_0_in));
  FDSE \slv_reg1_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[5]_i_1_n_0 ),
        .Q(ps_adc_period[5]),
        .S(p_0_in));
  FDSE \slv_reg1_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg0[6]_i_1_n_0 ),
        .Q(ps_adc_period[6]),
        .S(p_0_in));
  FDRE \slv_reg1_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[7]_i_1_n_0 ),
        .D(\slv_reg1[7]_i_2_n_0 ),
        .Q(ps_adc_period[7]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[8]_i_1_n_0 ),
        .Q(ps_adc_period[8]),
        .R(p_0_in));
  FDRE \slv_reg1_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg1[15]_i_1_n_0 ),
        .D(\slv_reg1[9]_i_1_n_0 ),
        .Q(ps_adc_period[9]),
        .R(p_0_in));
  LUT5 #(
    .INIT(32'h00200000)) 
    \slv_reg2[23]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in2_in),
        .O(\slv_reg2[23]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00200000)) 
    \slv_reg2[31]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in_1),
        .O(\slv_reg2[31]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00200000)) 
    \slv_reg2[7]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_6_out),
        .O(\slv_reg2[7]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h00200000)) 
    \slv_reg2[9]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_4_out),
        .O(\slv_reg2[9]_i_1_n_0 ));
  FDRE \slv_reg2_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[0]_i_2_n_0 ),
        .Q(ps_ad5270_cfg_val[0]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[10]_i_1_n_0 ),
        .Q(slv_reg2[10]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[11]_i_1_n_0 ),
        .Q(slv_reg2[11]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[12]_i_1_n_0 ),
        .Q(slv_reg2[12]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[13]_i_1_n_0 ),
        .Q(slv_reg2[13]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[14]_i_1_n_0 ),
        .Q(slv_reg2[14]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[15]_i_2_n_0 ),
        .Q(slv_reg2[15]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(p_0_in1_in),
        .Q(slv_reg2[16]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[17]_i_1_n_0 ),
        .Q(slv_reg2[17]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[18]_i_1_n_0 ),
        .Q(slv_reg2[18]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[19]_i_1_n_0 ),
        .Q(slv_reg2[19]),
        .R(p_0_in));
  FDSE \slv_reg2_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[1]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[1]),
        .S(p_0_in));
  FDRE \slv_reg2_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[20]_i_1_n_0 ),
        .Q(slv_reg2[20]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[21]_i_1_n_0 ),
        .Q(slv_reg2[21]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[22]_i_1_n_0 ),
        .Q(slv_reg2[22]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[23]_i_1_n_0 ),
        .D(\slv_reg3[23]_i_2_n_0 ),
        .Q(slv_reg2[23]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg3[24]_i_1_n_0 ),
        .Q(slv_reg2[24]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg3[25]_i_1_n_0 ),
        .Q(slv_reg2[25]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg3[26]_i_1_n_0 ),
        .Q(slv_reg2[26]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg3[27]_i_2_n_0 ),
        .Q(slv_reg2[27]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg0[28]_i_1_n_0 ),
        .Q(slv_reg2[28]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg0[29]_i_1_n_0 ),
        .Q(slv_reg2[29]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[2]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[2]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg0[30]_i_1_n_0 ),
        .Q(slv_reg2[30]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[31]_i_1_n_0 ),
        .D(\slv_reg0[31]_i_2_n_0 ),
        .Q(slv_reg2[31]),
        .R(p_0_in));
  FDSE \slv_reg2_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[3]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[3]),
        .S(p_0_in));
  FDRE \slv_reg2_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[4]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[4]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[5]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[5]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg0[6]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[6]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[7]_i_1_n_0 ),
        .D(\slv_reg1[7]_i_2_n_0 ),
        .Q(ps_ad5270_cfg_val[7]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[8]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[8]),
        .R(p_0_in));
  FDRE \slv_reg2_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg2[9]_i_1_n_0 ),
        .D(\slv_reg1[9]_i_1_n_0 ),
        .Q(ps_ad5270_cfg_val[9]),
        .R(p_0_in));
  (* SOFT_HLUTNM = "soft_lutpair10" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[16]_i_1 
       (.I0(wdata_hold[16]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[16]),
        .O(p_0_in1_in));
  (* SOFT_HLUTNM = "soft_lutpair10" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[17]_i_1 
       (.I0(wdata_hold[17]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[17]),
        .O(\slv_reg3[17]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair9" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[18]_i_1 
       (.I0(wdata_hold[18]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[18]),
        .O(\slv_reg3[18]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair9" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[19]_i_1 
       (.I0(wdata_hold[19]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[19]),
        .O(\slv_reg3[19]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[20]_i_1 
       (.I0(wdata_hold[20]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[20]),
        .O(\slv_reg3[20]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[21]_i_1 
       (.I0(wdata_hold[21]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[21]),
        .O(\slv_reg3[21]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[22]_i_1 
       (.I0(wdata_hold[22]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[22]),
        .O(\slv_reg3[22]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h20000000)) 
    \slv_reg3[23]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in2_in),
        .O(\slv_reg3[23]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[23]_i_2 
       (.I0(wdata_hold[23]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[23]),
        .O(\slv_reg3[23]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[24]_i_1 
       (.I0(wdata_hold[24]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[24]),
        .O(\slv_reg3[24]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[25]_i_1 
       (.I0(wdata_hold[25]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[25]),
        .O(\slv_reg3[25]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[26]_i_1 
       (.I0(wdata_hold[26]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[26]),
        .O(\slv_reg3[26]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h20000000)) 
    \slv_reg3[27]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_1_in_1),
        .O(\slv_reg3[27]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    \slv_reg3[27]_i_2 
       (.I0(wdata_hold[27]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WDATA[27]),
        .O(\slv_reg3[27]_i_2_n_0 ));
  LUT5 #(
    .INIT(32'h20000000)) 
    \slv_reg3[7]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_6_out),
        .O(\slv_reg3[7]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h20000000)) 
    \slv_reg3[9]_i_1 
       (.I0(p_0_in_0[1]),
        .I1(p_0_in_0[2]),
        .I2(wr_fire),
        .I3(p_0_in_0[0]),
        .I4(p_4_out),
        .O(\slv_reg3[9]_i_1_n_0 ));
  FDRE \slv_reg3_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[0]_i_2_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [0]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[10]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[10] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[11]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[11] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[12]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[12] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[13]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[13] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[14]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[14] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[15]_i_2_n_0 ),
        .Q(\slv_reg3_reg_n_0_[15] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(p_0_in1_in),
        .Q(\slv_reg3_reg[27]_0 [10]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[17]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [11]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[18]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [12]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[19]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [13]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[1]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [1]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[20]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [14]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[21]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [15]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[22]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [16]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[23]_i_1_n_0 ),
        .D(\slv_reg3[23]_i_2_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [17]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg3[24]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [18]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg3[25]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [19]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg3[26]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [20]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg3[27]_i_2_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [21]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg0[28]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[28] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg0[29]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[29] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[2]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [2]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg0[30]_i_1_n_0 ),
        .Q(\slv_reg3_reg_n_0_[30] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[27]_i_1_n_0 ),
        .D(\slv_reg0[31]_i_2_n_0 ),
        .Q(\slv_reg3_reg_n_0_[31] ),
        .R(p_0_in));
  FDRE \slv_reg3_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[3]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [3]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[4]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [4]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[5]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [5]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg0[6]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [6]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[7]_i_1_n_0 ),
        .D(\slv_reg1[7]_i_2_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [7]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[8]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [8]),
        .R(p_0_in));
  FDRE \slv_reg3_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(\slv_reg3[9]_i_1_n_0 ),
        .D(\slv_reg1[9]_i_1_n_0 ),
        .Q(\slv_reg3_reg[27]_0 [9]),
        .R(p_0_in));
  LUT6 #(
    .INIT(64'h0000000008000000)) 
    tvg_ram_we_i_1
       (.I0(p_0_in_0[1]),
        .I1(\slv_reg0[31]_i_2_n_0 ),
        .I2(p_0_in_0[2]),
        .I3(p_0_in_0[0]),
        .I4(p_1_in_1),
        .I5(ps_ad5270_cfg_valid_i_3_n_0),
        .O(tvg_ram_we_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair19" *) 
  LUT3 #(
    .INIT(8'hB8)) 
    tvg_ram_we_i_2
       (.I0(wstrb_hold[3]),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WSTRB[3]),
        .O(p_1_in_1));
  FDRE tvg_ram_we_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(tvg_ram_we_i_1_n_0),
        .Q(tvg_ram_we),
        .R(1'b0));
  LUT6 #(
    .INIT(64'h888A0002888A0000)) 
    w_pending_i_1
       (.I0(S_AXI_ARESETN),
        .I1(axi_bvalid_reg_0),
        .I2(S_AXI_AWVALID),
        .I3(aw_pending),
        .I4(w_pending_reg_n_0),
        .I5(S_AXI_WVALID),
        .O(w_pending_i_1_n_0));
  FDRE w_pending_reg
       (.C(S_AXI_ACLK),
        .CE(1'b1),
        .D(w_pending_i_1_n_0),
        .Q(w_pending_reg_n_0),
        .R(1'b0));
  FDRE \wdata_hold_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[0]),
        .Q(wdata_hold[0]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[10] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[10]),
        .Q(wdata_hold[10]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[11] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[11]),
        .Q(wdata_hold[11]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[12] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[12]),
        .Q(wdata_hold[12]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[13] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[13]),
        .Q(wdata_hold[13]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[14] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[14]),
        .Q(wdata_hold[14]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[15] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[15]),
        .Q(wdata_hold[15]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[16] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[16]),
        .Q(wdata_hold[16]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[17] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[17]),
        .Q(wdata_hold[17]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[18] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[18]),
        .Q(wdata_hold[18]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[19] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[19]),
        .Q(wdata_hold[19]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[1]),
        .Q(wdata_hold[1]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[20] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[20]),
        .Q(wdata_hold[20]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[21] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[21]),
        .Q(wdata_hold[21]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[22] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[22]),
        .Q(wdata_hold[22]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[23] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[23]),
        .Q(wdata_hold[23]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[24] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[24]),
        .Q(wdata_hold[24]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[25] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[25]),
        .Q(wdata_hold[25]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[26] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[26]),
        .Q(wdata_hold[26]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[27] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[27]),
        .Q(wdata_hold[27]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[28] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[28]),
        .Q(wdata_hold[28]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[29] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[29]),
        .Q(wdata_hold[29]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[2]),
        .Q(wdata_hold[2]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[30] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[30]),
        .Q(wdata_hold[30]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[31] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[31]),
        .Q(wdata_hold[31]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[3]),
        .Q(wdata_hold[3]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[4] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[4]),
        .Q(wdata_hold[4]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[5] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[5]),
        .Q(wdata_hold[5]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[6] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[6]),
        .Q(wdata_hold[6]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[7] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[7]),
        .Q(wdata_hold[7]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[8] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[8]),
        .Q(wdata_hold[8]),
        .R(p_0_in));
  FDRE \wdata_hold_reg[9] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WDATA[9]),
        .Q(wdata_hold[9]),
        .R(p_0_in));
  LUT3 #(
    .INIT(8'h10)) 
    \wstrb_hold[3]_i_1 
       (.I0(axi_bvalid_reg_0),
        .I1(w_pending_reg_n_0),
        .I2(S_AXI_WVALID),
        .O(w_hs));
  FDRE \wstrb_hold_reg[0] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WSTRB[0]),
        .Q(wstrb_hold[0]),
        .R(p_0_in));
  FDRE \wstrb_hold_reg[1] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WSTRB[1]),
        .Q(wstrb_hold[1]),
        .R(p_0_in));
  FDRE \wstrb_hold_reg[2] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WSTRB[2]),
        .Q(wstrb_hold[2]),
        .R(p_0_in));
  FDRE \wstrb_hold_reg[3] 
       (.C(S_AXI_ACLK),
        .CE(w_hs),
        .D(S_AXI_WSTRB[3]),
        .Q(wstrb_hold[3]),
        .R(p_0_in));
endmodule
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

endmodule
`endif
