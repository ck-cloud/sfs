-- Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
-- Date        : Mon Nov  2 10:35:46 2026
-- Host        : t68XM running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode synth_stub
--               C:/Users/ck/Desktop/personl/fpag_word/zynq_ad4000_v16/zynq_ad4000_v1.srcs/sources_1/bd/design_1/ip/design_1_sonar_axi_ctrl_0_0/design_1_sonar_axi_ctrl_0_0_stub.vhdl
-- Design      : design_1_sonar_axi_ctrl_0_0
-- Purpose     : Stub declaration of top-level module interface
-- Device      : xc7z010clg400-2
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity design_1_sonar_axi_ctrl_0_0 is
  Port ( 
    S_AXI_ACLK : in STD_LOGIC;
    S_AXI_ARESETN : in STD_LOGIC;
    S_AXI_AWADDR : in STD_LOGIC_VECTOR ( 4 downto 0 );
    S_AXI_AWVALID : in STD_LOGIC;
    S_AXI_AWREADY : out STD_LOGIC;
    S_AXI_WDATA : in STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXI_WSTRB : in STD_LOGIC_VECTOR ( 3 downto 0 );
    S_AXI_WVALID : in STD_LOGIC;
    S_AXI_WREADY : out STD_LOGIC;
    S_AXI_BRESP : out STD_LOGIC_VECTOR ( 1 downto 0 );
    S_AXI_BVALID : out STD_LOGIC;
    S_AXI_BREADY : in STD_LOGIC;
    S_AXI_ARADDR : in STD_LOGIC_VECTOR ( 4 downto 0 );
    S_AXI_ARVALID : in STD_LOGIC;
    S_AXI_ARREADY : out STD_LOGIC;
    S_AXI_RDATA : out STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXI_RRESP : out STD_LOGIC_VECTOR ( 1 downto 0 );
    S_AXI_RVALID : out STD_LOGIC;
    S_AXI_RREADY : in STD_LOGIC;
    ps_ctrl_enable : out STD_LOGIC;
    ps_adc_run : out STD_LOGIC;
    ps_sonar_tx_en : out STD_LOGIC;
    ps_dsp_use_sim : out STD_LOGIC;
    ps_adc_data_mode : out STD_LOGIC_VECTOR ( 1 downto 0 );
    ps_ad5270_mode : out STD_LOGIC;
    ps_adc_period : out STD_LOGIC_VECTOR ( 15 downto 0 );
    ps_ad5270_cfg_valid : out STD_LOGIC;
    ps_ad5270_cfg_val : out STD_LOGIC_VECTOR ( 9 downto 0 );
    tvg_ram_we : out STD_LOGIC;
    tvg_ram_waddr : out STD_LOGIC_VECTOR ( 11 downto 0 );
    tvg_ram_wdata : out STD_LOGIC_VECTOR ( 9 downto 0 );
    status_tx_seq : in STD_LOGIC_VECTOR ( 31 downto 0 );
    status_abs_sample : in STD_LOGIC_VECTOR ( 31 downto 0 )
  );

end design_1_sonar_axi_ctrl_0_0;

architecture stub of design_1_sonar_axi_ctrl_0_0 is
attribute syn_black_box : boolean;
attribute black_box_pad_pin : string;
attribute syn_black_box of stub : architecture is true;
attribute black_box_pad_pin of stub : architecture is "S_AXI_ACLK,S_AXI_ARESETN,S_AXI_AWADDR[4:0],S_AXI_AWVALID,S_AXI_AWREADY,S_AXI_WDATA[31:0],S_AXI_WSTRB[3:0],S_AXI_WVALID,S_AXI_WREADY,S_AXI_BRESP[1:0],S_AXI_BVALID,S_AXI_BREADY,S_AXI_ARADDR[4:0],S_AXI_ARVALID,S_AXI_ARREADY,S_AXI_RDATA[31:0],S_AXI_RRESP[1:0],S_AXI_RVALID,S_AXI_RREADY,ps_ctrl_enable,ps_adc_run,ps_sonar_tx_en,ps_dsp_use_sim,ps_adc_data_mode[1:0],ps_ad5270_mode,ps_adc_period[15:0],ps_ad5270_cfg_valid,ps_ad5270_cfg_val[9:0],tvg_ram_we,tvg_ram_waddr[11:0],tvg_ram_wdata[9:0],status_tx_seq[31:0],status_abs_sample[31:0]";
attribute X_CORE_INFO : string;
attribute X_CORE_INFO of stub : architecture is "sonar_axi_ctrl,Vivado 2018.3";
begin
end;
