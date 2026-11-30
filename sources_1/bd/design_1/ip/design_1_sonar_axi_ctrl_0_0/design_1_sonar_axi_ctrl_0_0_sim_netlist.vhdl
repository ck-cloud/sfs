-- Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
-- Date        : Mon Nov  2 10:35:46 2026
-- Host        : t68XM running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim
--               C:/Users/ck/Desktop/personl/fpag_word/zynq_ad4000_v16/zynq_ad4000_v1.srcs/sources_1/bd/design_1/ip/design_1_sonar_axi_ctrl_0_0/design_1_sonar_axi_ctrl_0_0_sim_netlist.vhdl
-- Design      : design_1_sonar_axi_ctrl_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xc7z010clg400-2
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl is
  port (
    axi_rvalid_reg_0 : out STD_LOGIC;
    axi_bvalid_reg_0 : out STD_LOGIC;
    Q : out STD_LOGIC_VECTOR ( 6 downto 0 );
    ps_adc_period : out STD_LOGIC_VECTOR ( 15 downto 0 );
    ps_ad5270_cfg_val : out STD_LOGIC_VECTOR ( 9 downto 0 );
    \slv_reg3_reg[27]_0\ : out STD_LOGIC_VECTOR ( 21 downto 0 );
    S_AXI_RDATA : out STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXI_AWREADY : out STD_LOGIC;
    S_AXI_WREADY : out STD_LOGIC;
    S_AXI_ARREADY : out STD_LOGIC;
    ps_ad5270_cfg_valid : out STD_LOGIC;
    tvg_ram_we : out STD_LOGIC;
    S_AXI_ARVALID : in STD_LOGIC;
    S_AXI_AWVALID : in STD_LOGIC;
    S_AXI_AWADDR : in STD_LOGIC_VECTOR ( 2 downto 0 );
    S_AXI_ARESETN : in STD_LOGIC;
    S_AXI_ACLK : in STD_LOGIC;
    S_AXI_WSTRB : in STD_LOGIC_VECTOR ( 3 downto 0 );
    S_AXI_WDATA : in STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXI_ARADDR : in STD_LOGIC_VECTOR ( 2 downto 0 );
    status_abs_sample : in STD_LOGIC_VECTOR ( 31 downto 0 );
    status_tx_seq : in STD_LOGIC_VECTOR ( 31 downto 0 );
    S_AXI_WVALID : in STD_LOGIC;
    S_AXI_BREADY : in STD_LOGIC;
    S_AXI_RREADY : in STD_LOGIC
  );
  attribute ORIG_REF_NAME : string;
  attribute ORIG_REF_NAME of design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl : entity is "sonar_axi_ctrl";
end design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl;

architecture STRUCTURE of design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl is
  signal \^q\ : STD_LOGIC_VECTOR ( 6 downto 0 );
  signal aw_pending : STD_LOGIC;
  signal aw_pending_i_1_n_0 : STD_LOGIC;
  signal awaddr_hold : STD_LOGIC_VECTOR ( 4 downto 2 );
  signal \awaddr_hold[2]_i_1_n_0\ : STD_LOGIC;
  signal \awaddr_hold[3]_i_1_n_0\ : STD_LOGIC;
  signal \awaddr_hold[4]_i_1_n_0\ : STD_LOGIC;
  signal axi_bvalid_i_1_n_0 : STD_LOGIC;
  signal \^axi_bvalid_reg_0\ : STD_LOGIC;
  signal \axi_rdata[0]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[10]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[11]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[12]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[13]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[14]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[15]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[16]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[17]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[18]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[19]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[1]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[20]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[21]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[22]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[23]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[24]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[25]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[26]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[27]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[28]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[29]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[2]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[30]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[31]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[31]_i_4_n_0\ : STD_LOGIC;
  signal \axi_rdata[3]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[4]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[5]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[6]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[7]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[8]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata[9]_i_2_n_0\ : STD_LOGIC;
  signal \axi_rdata__0\ : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal axi_rvalid_i_1_n_0 : STD_LOGIC;
  signal \^axi_rvalid_reg_0\ : STD_LOGIC;
  signal p_0_in : STD_LOGIC;
  signal p_0_in1_in : STD_LOGIC;
  signal p_0_in_0 : STD_LOGIC_VECTOR ( 2 downto 0 );
  signal p_1_in : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal p_1_in2_in : STD_LOGIC;
  signal p_1_in_1 : STD_LOGIC;
  signal p_4_out : STD_LOGIC;
  signal p_6_out : STD_LOGIC;
  signal \^ps_ad5270_cfg_val\ : STD_LOGIC_VECTOR ( 9 downto 0 );
  signal ps_ad5270_cfg_valid_i_1_n_0 : STD_LOGIC;
  signal ps_ad5270_cfg_valid_i_3_n_0 : STD_LOGIC;
  signal \^ps_adc_period\ : STD_LOGIC_VECTOR ( 15 downto 0 );
  signal \slv_reg0[0]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg0[1]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[28]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[29]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[2]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[30]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[31]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg0[3]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[4]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[5]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0[6]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[10]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[11]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[12]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[13]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[14]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[15]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[16]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[17]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[18]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[19]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[20]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[21]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[22]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[23]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[24]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[25]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[26]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[27]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[28]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[29]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[30]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[31]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[7]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[8]\ : STD_LOGIC;
  signal \slv_reg0_reg_n_0_[9]\ : STD_LOGIC;
  signal slv_reg1 : STD_LOGIC_VECTOR ( 31 downto 16 );
  signal \slv_reg1[10]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[11]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[12]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[13]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[14]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[15]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[15]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg1[23]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[31]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[7]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[7]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg1[8]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg1[9]_i_1_n_0\ : STD_LOGIC;
  signal slv_reg2 : STD_LOGIC_VECTOR ( 31 downto 10 );
  signal \slv_reg2[23]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg2[31]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg2[7]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg2[9]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[17]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[18]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[19]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[20]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[21]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[22]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[23]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[23]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg3[24]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[25]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[26]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[27]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[27]_i_2_n_0\ : STD_LOGIC;
  signal \slv_reg3[7]_i_1_n_0\ : STD_LOGIC;
  signal \slv_reg3[9]_i_1_n_0\ : STD_LOGIC;
  signal \^slv_reg3_reg[27]_0\ : STD_LOGIC_VECTOR ( 21 downto 0 );
  signal \slv_reg3_reg_n_0_[10]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[11]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[12]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[13]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[14]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[15]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[28]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[29]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[30]\ : STD_LOGIC;
  signal \slv_reg3_reg_n_0_[31]\ : STD_LOGIC;
  signal tvg_ram_we_i_1_n_0 : STD_LOGIC;
  signal w_hs : STD_LOGIC;
  signal w_pending_i_1_n_0 : STD_LOGIC;
  signal w_pending_reg_n_0 : STD_LOGIC;
  signal wdata_hold : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal wr_fire : STD_LOGIC;
  signal wstrb_hold : STD_LOGIC_VECTOR ( 3 downto 0 );
  attribute SOFT_HLUTNM : string;
  attribute SOFT_HLUTNM of S_AXI_ARREADY_INST_0 : label is "soft_lutpair1";
  attribute SOFT_HLUTNM of S_AXI_AWREADY_INST_0 : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of S_AXI_WREADY_INST_0 : label is "soft_lutpair2";
  attribute SOFT_HLUTNM of axi_bvalid_i_1 : label is "soft_lutpair2";
  attribute SOFT_HLUTNM of axi_bvalid_i_2 : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of axi_rvalid_i_1 : label is "soft_lutpair1";
  attribute SOFT_HLUTNM of ps_ad5270_cfg_valid_i_2 : label is "soft_lutpair19";
  attribute SOFT_HLUTNM of \slv_reg0[0]_i_2\ : label is "soft_lutpair18";
  attribute SOFT_HLUTNM of \slv_reg0[0]_i_3\ : label is "soft_lutpair20";
  attribute SOFT_HLUTNM of \slv_reg0[0]_i_4\ : label is "soft_lutpair20";
  attribute SOFT_HLUTNM of \slv_reg0[0]_i_6\ : label is "soft_lutpair21";
  attribute SOFT_HLUTNM of \slv_reg0[1]_i_1\ : label is "soft_lutpair18";
  attribute SOFT_HLUTNM of \slv_reg0[28]_i_1\ : label is "soft_lutpair6";
  attribute SOFT_HLUTNM of \slv_reg0[29]_i_1\ : label is "soft_lutpair5";
  attribute SOFT_HLUTNM of \slv_reg0[2]_i_1\ : label is "soft_lutpair17";
  attribute SOFT_HLUTNM of \slv_reg0[30]_i_1\ : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \slv_reg0[31]_i_2\ : label is "soft_lutpair3";
  attribute SOFT_HLUTNM of \slv_reg0[3]_i_1\ : label is "soft_lutpair17";
  attribute SOFT_HLUTNM of \slv_reg0[4]_i_1\ : label is "soft_lutpair16";
  attribute SOFT_HLUTNM of \slv_reg0[5]_i_1\ : label is "soft_lutpair16";
  attribute SOFT_HLUTNM of \slv_reg0[6]_i_1\ : label is "soft_lutpair15";
  attribute SOFT_HLUTNM of \slv_reg1[10]_i_1\ : label is "soft_lutpair13";
  attribute SOFT_HLUTNM of \slv_reg1[11]_i_1\ : label is "soft_lutpair13";
  attribute SOFT_HLUTNM of \slv_reg1[12]_i_1\ : label is "soft_lutpair12";
  attribute SOFT_HLUTNM of \slv_reg1[13]_i_1\ : label is "soft_lutpair12";
  attribute SOFT_HLUTNM of \slv_reg1[14]_i_1\ : label is "soft_lutpair11";
  attribute SOFT_HLUTNM of \slv_reg1[15]_i_2\ : label is "soft_lutpair11";
  attribute SOFT_HLUTNM of \slv_reg1[15]_i_3\ : label is "soft_lutpair21";
  attribute SOFT_HLUTNM of \slv_reg1[7]_i_2\ : label is "soft_lutpair15";
  attribute SOFT_HLUTNM of \slv_reg1[8]_i_1\ : label is "soft_lutpair14";
  attribute SOFT_HLUTNM of \slv_reg1[9]_i_1\ : label is "soft_lutpair14";
  attribute SOFT_HLUTNM of \slv_reg3[16]_i_1\ : label is "soft_lutpair10";
  attribute SOFT_HLUTNM of \slv_reg3[17]_i_1\ : label is "soft_lutpair10";
  attribute SOFT_HLUTNM of \slv_reg3[18]_i_1\ : label is "soft_lutpair9";
  attribute SOFT_HLUTNM of \slv_reg3[19]_i_1\ : label is "soft_lutpair9";
  attribute SOFT_HLUTNM of \slv_reg3[20]_i_1\ : label is "soft_lutpair8";
  attribute SOFT_HLUTNM of \slv_reg3[21]_i_1\ : label is "soft_lutpair7";
  attribute SOFT_HLUTNM of \slv_reg3[22]_i_1\ : label is "soft_lutpair8";
  attribute SOFT_HLUTNM of \slv_reg3[23]_i_2\ : label is "soft_lutpair6";
  attribute SOFT_HLUTNM of \slv_reg3[24]_i_1\ : label is "soft_lutpair5";
  attribute SOFT_HLUTNM of \slv_reg3[25]_i_1\ : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \slv_reg3[26]_i_1\ : label is "soft_lutpair3";
  attribute SOFT_HLUTNM of \slv_reg3[27]_i_2\ : label is "soft_lutpair7";
  attribute SOFT_HLUTNM of tvg_ram_we_i_2 : label is "soft_lutpair19";
begin
  Q(6 downto 0) <= \^q\(6 downto 0);
  axi_bvalid_reg_0 <= \^axi_bvalid_reg_0\;
  axi_rvalid_reg_0 <= \^axi_rvalid_reg_0\;
  ps_ad5270_cfg_val(9 downto 0) <= \^ps_ad5270_cfg_val\(9 downto 0);
  ps_adc_period(15 downto 0) <= \^ps_adc_period\(15 downto 0);
  \slv_reg3_reg[27]_0\(21 downto 0) <= \^slv_reg3_reg[27]_0\(21 downto 0);
S_AXI_ARREADY_INST_0: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => \^axi_rvalid_reg_0\,
      O => S_AXI_ARREADY
    );
S_AXI_AWREADY_INST_0: unisim.vcomponents.LUT2
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => aw_pending,
      I1 => \^axi_bvalid_reg_0\,
      O => S_AXI_AWREADY
    );
S_AXI_WREADY_INST_0: unisim.vcomponents.LUT2
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => w_pending_reg_n_0,
      I1 => \^axi_bvalid_reg_0\,
      O => S_AXI_WREADY
    );
aw_pending_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"880088008800AA20"
    )
        port map (
      I0 => S_AXI_ARESETN,
      I1 => \^axi_bvalid_reg_0\,
      I2 => S_AXI_AWVALID,
      I3 => aw_pending,
      I4 => w_pending_reg_n_0,
      I5 => S_AXI_WVALID,
      O => aw_pending_i_1_n_0
    );
aw_pending_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => aw_pending_i_1_n_0,
      Q => aw_pending,
      R => '0'
    );
\awaddr_hold[2]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AABAAA8A00000000"
    )
        port map (
      I0 => awaddr_hold(2),
      I1 => aw_pending,
      I2 => S_AXI_AWVALID,
      I3 => \^axi_bvalid_reg_0\,
      I4 => S_AXI_AWADDR(0),
      I5 => S_AXI_ARESETN,
      O => \awaddr_hold[2]_i_1_n_0\
    );
\awaddr_hold[3]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AABAAA8A00000000"
    )
        port map (
      I0 => awaddr_hold(3),
      I1 => aw_pending,
      I2 => S_AXI_AWVALID,
      I3 => \^axi_bvalid_reg_0\,
      I4 => S_AXI_AWADDR(1),
      I5 => S_AXI_ARESETN,
      O => \awaddr_hold[3]_i_1_n_0\
    );
\awaddr_hold[4]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AABAAA8A00000000"
    )
        port map (
      I0 => awaddr_hold(4),
      I1 => aw_pending,
      I2 => S_AXI_AWVALID,
      I3 => \^axi_bvalid_reg_0\,
      I4 => S_AXI_AWADDR(2),
      I5 => S_AXI_ARESETN,
      O => \awaddr_hold[4]_i_1_n_0\
    );
\awaddr_hold_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => \awaddr_hold[2]_i_1_n_0\,
      Q => awaddr_hold(2),
      R => '0'
    );
\awaddr_hold_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => \awaddr_hold[3]_i_1_n_0\,
      Q => awaddr_hold(3),
      R => '0'
    );
\awaddr_hold_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => \awaddr_hold[4]_i_1_n_0\,
      Q => awaddr_hold(4),
      R => '0'
    );
axi_bvalid_i_1: unisim.vcomponents.LUT4
    generic map(
      INIT => X"08C8"
    )
        port map (
      I0 => wr_fire,
      I1 => S_AXI_ARESETN,
      I2 => \^axi_bvalid_reg_0\,
      I3 => S_AXI_BREADY,
      O => axi_bvalid_i_1_n_0
    );
axi_bvalid_i_2: unisim.vcomponents.LUT5
    generic map(
      INIT => X"54545400"
    )
        port map (
      I0 => \^axi_bvalid_reg_0\,
      I1 => S_AXI_AWVALID,
      I2 => aw_pending,
      I3 => w_pending_reg_n_0,
      I4 => S_AXI_WVALID,
      O => wr_fire
    );
axi_bvalid_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => axi_bvalid_i_1_n_0,
      Q => \^axi_bvalid_reg_0\,
      R => '0'
    );
\axi_rdata[0]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[0]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(0),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(0),
      O => \axi_rdata__0\(0)
    );
\axi_rdata[0]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(0),
      I1 => \^ps_ad5270_cfg_val\(0),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(0),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(0),
      O => \axi_rdata[0]_i_2_n_0\
    );
\axi_rdata[10]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[10]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(10),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(10),
      O => \axi_rdata__0\(10)
    );
\axi_rdata[10]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[10]\,
      I1 => slv_reg2(10),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(10),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[10]\,
      O => \axi_rdata[10]_i_2_n_0\
    );
\axi_rdata[11]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[11]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(11),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(11),
      O => \axi_rdata__0\(11)
    );
\axi_rdata[11]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[11]\,
      I1 => slv_reg2(11),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(11),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[11]\,
      O => \axi_rdata[11]_i_2_n_0\
    );
\axi_rdata[12]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[12]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(12),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(12),
      O => \axi_rdata__0\(12)
    );
\axi_rdata[12]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[12]\,
      I1 => slv_reg2(12),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(12),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[12]\,
      O => \axi_rdata[12]_i_2_n_0\
    );
\axi_rdata[13]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[13]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(13),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(13),
      O => \axi_rdata__0\(13)
    );
\axi_rdata[13]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[13]\,
      I1 => slv_reg2(13),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(13),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[13]\,
      O => \axi_rdata[13]_i_2_n_0\
    );
\axi_rdata[14]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[14]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(14),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(14),
      O => \axi_rdata__0\(14)
    );
\axi_rdata[14]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[14]\,
      I1 => slv_reg2(14),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(14),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[14]\,
      O => \axi_rdata[14]_i_2_n_0\
    );
\axi_rdata[15]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[15]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(15),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(15),
      O => \axi_rdata__0\(15)
    );
\axi_rdata[15]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[15]\,
      I1 => slv_reg2(15),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(15),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[15]\,
      O => \axi_rdata[15]_i_2_n_0\
    );
\axi_rdata[16]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[16]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(16),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(16),
      O => \axi_rdata__0\(16)
    );
\axi_rdata[16]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(10),
      I1 => slv_reg2(16),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(16),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[16]\,
      O => \axi_rdata[16]_i_2_n_0\
    );
\axi_rdata[17]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[17]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(17),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(17),
      O => \axi_rdata__0\(17)
    );
\axi_rdata[17]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(11),
      I1 => slv_reg2(17),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(17),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[17]\,
      O => \axi_rdata[17]_i_2_n_0\
    );
\axi_rdata[18]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[18]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(18),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(18),
      O => \axi_rdata__0\(18)
    );
\axi_rdata[18]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(12),
      I1 => slv_reg2(18),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(18),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[18]\,
      O => \axi_rdata[18]_i_2_n_0\
    );
\axi_rdata[19]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[19]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(19),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(19),
      O => \axi_rdata__0\(19)
    );
\axi_rdata[19]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(13),
      I1 => slv_reg2(19),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(19),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[19]\,
      O => \axi_rdata[19]_i_2_n_0\
    );
\axi_rdata[1]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[1]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(1),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(1),
      O => \axi_rdata__0\(1)
    );
\axi_rdata[1]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(1),
      I1 => \^ps_ad5270_cfg_val\(1),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(1),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(1),
      O => \axi_rdata[1]_i_2_n_0\
    );
\axi_rdata[20]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[20]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(20),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(20),
      O => \axi_rdata__0\(20)
    );
\axi_rdata[20]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(14),
      I1 => slv_reg2(20),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(20),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[20]\,
      O => \axi_rdata[20]_i_2_n_0\
    );
\axi_rdata[21]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[21]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(21),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(21),
      O => \axi_rdata__0\(21)
    );
\axi_rdata[21]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(15),
      I1 => slv_reg2(21),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(21),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[21]\,
      O => \axi_rdata[21]_i_2_n_0\
    );
\axi_rdata[22]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[22]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(22),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(22),
      O => \axi_rdata__0\(22)
    );
\axi_rdata[22]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(16),
      I1 => slv_reg2(22),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(22),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[22]\,
      O => \axi_rdata[22]_i_2_n_0\
    );
\axi_rdata[23]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[23]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(23),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(23),
      O => \axi_rdata__0\(23)
    );
\axi_rdata[23]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(17),
      I1 => slv_reg2(23),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(23),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[23]\,
      O => \axi_rdata[23]_i_2_n_0\
    );
\axi_rdata[24]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[24]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(24),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(24),
      O => \axi_rdata__0\(24)
    );
\axi_rdata[24]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(18),
      I1 => slv_reg2(24),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(24),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[24]\,
      O => \axi_rdata[24]_i_2_n_0\
    );
\axi_rdata[25]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[25]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(25),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(25),
      O => \axi_rdata__0\(25)
    );
\axi_rdata[25]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(19),
      I1 => slv_reg2(25),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(25),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[25]\,
      O => \axi_rdata[25]_i_2_n_0\
    );
\axi_rdata[26]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[26]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(26),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(26),
      O => \axi_rdata__0\(26)
    );
\axi_rdata[26]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(20),
      I1 => slv_reg2(26),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(26),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[26]\,
      O => \axi_rdata[26]_i_2_n_0\
    );
\axi_rdata[27]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[27]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(27),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(27),
      O => \axi_rdata__0\(27)
    );
\axi_rdata[27]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(21),
      I1 => slv_reg2(27),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(27),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[27]\,
      O => \axi_rdata[27]_i_2_n_0\
    );
\axi_rdata[28]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[28]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(28),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(28),
      O => \axi_rdata__0\(28)
    );
\axi_rdata[28]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[28]\,
      I1 => slv_reg2(28),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(28),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[28]\,
      O => \axi_rdata[28]_i_2_n_0\
    );
\axi_rdata[29]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[29]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(29),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(29),
      O => \axi_rdata__0\(29)
    );
\axi_rdata[29]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[29]\,
      I1 => slv_reg2(29),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(29),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[29]\,
      O => \axi_rdata[29]_i_2_n_0\
    );
\axi_rdata[2]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[2]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(2),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(2),
      O => \axi_rdata__0\(2)
    );
\axi_rdata[2]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(2),
      I1 => \^ps_ad5270_cfg_val\(2),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(2),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(2),
      O => \axi_rdata[2]_i_2_n_0\
    );
\axi_rdata[30]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[30]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(30),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(30),
      O => \axi_rdata__0\(30)
    );
\axi_rdata[30]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[30]\,
      I1 => slv_reg2(30),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(30),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[30]\,
      O => \axi_rdata[30]_i_2_n_0\
    );
\axi_rdata[31]_i_1\: unisim.vcomponents.LUT1
    generic map(
      INIT => X"1"
    )
        port map (
      I0 => S_AXI_ARESETN,
      O => p_0_in
    );
\axi_rdata[31]_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"2"
    )
        port map (
      I0 => S_AXI_ARVALID,
      I1 => \^axi_rvalid_reg_0\,
      O => \axi_rdata[31]_i_2_n_0\
    );
\axi_rdata[31]_i_3\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[31]_i_4_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(31),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(31),
      O => \axi_rdata__0\(31)
    );
\axi_rdata[31]_i_4\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \slv_reg3_reg_n_0_[31]\,
      I1 => slv_reg2(31),
      I2 => S_AXI_ARADDR(1),
      I3 => slv_reg1(31),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[31]\,
      O => \axi_rdata[31]_i_4_n_0\
    );
\axi_rdata[3]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[3]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(3),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(3),
      O => \axi_rdata__0\(3)
    );
\axi_rdata[3]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(3),
      I1 => \^ps_ad5270_cfg_val\(3),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(3),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(3),
      O => \axi_rdata[3]_i_2_n_0\
    );
\axi_rdata[4]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[4]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(4),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(4),
      O => \axi_rdata__0\(4)
    );
\axi_rdata[4]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(4),
      I1 => \^ps_ad5270_cfg_val\(4),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(4),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(4),
      O => \axi_rdata[4]_i_2_n_0\
    );
\axi_rdata[5]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[5]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(5),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(5),
      O => \axi_rdata__0\(5)
    );
\axi_rdata[5]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(5),
      I1 => \^ps_ad5270_cfg_val\(5),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(5),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(5),
      O => \axi_rdata[5]_i_2_n_0\
    );
\axi_rdata[6]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[6]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(6),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(6),
      O => \axi_rdata__0\(6)
    );
\axi_rdata[6]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(6),
      I1 => \^ps_ad5270_cfg_val\(6),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(6),
      I4 => S_AXI_ARADDR(0),
      I5 => \^q\(6),
      O => \axi_rdata[6]_i_2_n_0\
    );
\axi_rdata[7]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[7]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(7),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(7),
      O => \axi_rdata__0\(7)
    );
\axi_rdata[7]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(7),
      I1 => \^ps_ad5270_cfg_val\(7),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(7),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[7]\,
      O => \axi_rdata[7]_i_2_n_0\
    );
\axi_rdata[8]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"3A0A3A3A3A0A0A0A"
    )
        port map (
      I0 => \axi_rdata[8]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(8),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(8),
      O => \axi_rdata__0\(8)
    );
\axi_rdata[8]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(8),
      I1 => \^ps_ad5270_cfg_val\(8),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(8),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[8]\,
      O => \axi_rdata[8]_i_2_n_0\
    );
\axi_rdata[9]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FACAFAFAFACACACA"
    )
        port map (
      I0 => \axi_rdata[9]_i_2_n_0\,
      I1 => S_AXI_ARADDR(1),
      I2 => S_AXI_ARADDR(2),
      I3 => status_abs_sample(9),
      I4 => S_AXI_ARADDR(0),
      I5 => status_tx_seq(9),
      O => \axi_rdata__0\(9)
    );
\axi_rdata[9]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AFA0CFCFAFA0C0C0"
    )
        port map (
      I0 => \^slv_reg3_reg[27]_0\(9),
      I1 => \^ps_ad5270_cfg_val\(9),
      I2 => S_AXI_ARADDR(1),
      I3 => \^ps_adc_period\(9),
      I4 => S_AXI_ARADDR(0),
      I5 => \slv_reg0_reg_n_0_[9]\,
      O => \axi_rdata[9]_i_2_n_0\
    );
\axi_rdata_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(0),
      Q => S_AXI_RDATA(0),
      R => p_0_in
    );
\axi_rdata_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(10),
      Q => S_AXI_RDATA(10),
      R => p_0_in
    );
\axi_rdata_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(11),
      Q => S_AXI_RDATA(11),
      R => p_0_in
    );
\axi_rdata_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(12),
      Q => S_AXI_RDATA(12),
      R => p_0_in
    );
\axi_rdata_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(13),
      Q => S_AXI_RDATA(13),
      R => p_0_in
    );
\axi_rdata_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(14),
      Q => S_AXI_RDATA(14),
      R => p_0_in
    );
\axi_rdata_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(15),
      Q => S_AXI_RDATA(15),
      R => p_0_in
    );
\axi_rdata_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(16),
      Q => S_AXI_RDATA(16),
      R => p_0_in
    );
\axi_rdata_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(17),
      Q => S_AXI_RDATA(17),
      R => p_0_in
    );
\axi_rdata_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(18),
      Q => S_AXI_RDATA(18),
      R => p_0_in
    );
\axi_rdata_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(19),
      Q => S_AXI_RDATA(19),
      R => p_0_in
    );
\axi_rdata_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(1),
      Q => S_AXI_RDATA(1),
      R => p_0_in
    );
\axi_rdata_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(20),
      Q => S_AXI_RDATA(20),
      R => p_0_in
    );
\axi_rdata_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(21),
      Q => S_AXI_RDATA(21),
      R => p_0_in
    );
\axi_rdata_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(22),
      Q => S_AXI_RDATA(22),
      R => p_0_in
    );
\axi_rdata_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(23),
      Q => S_AXI_RDATA(23),
      R => p_0_in
    );
\axi_rdata_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(24),
      Q => S_AXI_RDATA(24),
      R => p_0_in
    );
\axi_rdata_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(25),
      Q => S_AXI_RDATA(25),
      R => p_0_in
    );
\axi_rdata_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(26),
      Q => S_AXI_RDATA(26),
      R => p_0_in
    );
\axi_rdata_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(27),
      Q => S_AXI_RDATA(27),
      R => p_0_in
    );
\axi_rdata_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(28),
      Q => S_AXI_RDATA(28),
      R => p_0_in
    );
\axi_rdata_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(29),
      Q => S_AXI_RDATA(29),
      R => p_0_in
    );
\axi_rdata_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(2),
      Q => S_AXI_RDATA(2),
      R => p_0_in
    );
\axi_rdata_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(30),
      Q => S_AXI_RDATA(30),
      R => p_0_in
    );
\axi_rdata_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(31),
      Q => S_AXI_RDATA(31),
      R => p_0_in
    );
\axi_rdata_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(3),
      Q => S_AXI_RDATA(3),
      R => p_0_in
    );
\axi_rdata_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(4),
      Q => S_AXI_RDATA(4),
      R => p_0_in
    );
\axi_rdata_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(5),
      Q => S_AXI_RDATA(5),
      R => p_0_in
    );
\axi_rdata_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(6),
      Q => S_AXI_RDATA(6),
      R => p_0_in
    );
\axi_rdata_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(7),
      Q => S_AXI_RDATA(7),
      R => p_0_in
    );
\axi_rdata_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(8),
      Q => S_AXI_RDATA(8),
      R => p_0_in
    );
\axi_rdata_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \axi_rdata[31]_i_2_n_0\,
      D => \axi_rdata__0\(9),
      Q => S_AXI_RDATA(9),
      R => p_0_in
    );
axi_rvalid_i_1: unisim.vcomponents.LUT4
    generic map(
      INIT => X"7200"
    )
        port map (
      I0 => \^axi_rvalid_reg_0\,
      I1 => S_AXI_RREADY,
      I2 => S_AXI_ARVALID,
      I3 => S_AXI_ARESETN,
      O => axi_rvalid_i_1_n_0
    );
axi_rvalid_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => axi_rvalid_i_1_n_0,
      Q => \^axi_rvalid_reg_0\,
      R => '0'
    );
ps_ad5270_cfg_valid_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000000000800"
    )
        port map (
      I0 => p_1_in2_in,
      I1 => p_0_in1_in,
      I2 => p_0_in_0(0),
      I3 => p_0_in_0(1),
      I4 => p_0_in_0(2),
      I5 => ps_ad5270_cfg_valid_i_3_n_0,
      O => ps_ad5270_cfg_valid_i_1_n_0
    );
ps_ad5270_cfg_valid_i_2: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wstrb_hold(2),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WSTRB(2),
      O => p_1_in2_in
    );
ps_ad5270_cfg_valid_i_3: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FFFFFFFF575757FF"
    )
        port map (
      I0 => S_AXI_ARESETN,
      I1 => S_AXI_WVALID,
      I2 => w_pending_reg_n_0,
      I3 => aw_pending,
      I4 => S_AXI_AWVALID,
      I5 => \^axi_bvalid_reg_0\,
      O => ps_ad5270_cfg_valid_i_3_n_0
    );
ps_ad5270_cfg_valid_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => ps_ad5270_cfg_valid_i_1_n_0,
      Q => ps_ad5270_cfg_valid,
      R => '0'
    );
\slv_reg0[0]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00100000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_6_out,
      O => p_1_in(0)
    );
\slv_reg0[0]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(0),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(0),
      O => \slv_reg0[0]_i_2_n_0\
    );
\slv_reg0[0]_i_3\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => awaddr_hold(3),
      I1 => aw_pending,
      I2 => S_AXI_AWADDR(1),
      O => p_0_in_0(1)
    );
\slv_reg0[0]_i_4\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => awaddr_hold(4),
      I1 => aw_pending,
      I2 => S_AXI_AWADDR(2),
      O => p_0_in_0(2)
    );
\slv_reg0[0]_i_5\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => awaddr_hold(2),
      I1 => aw_pending,
      I2 => S_AXI_AWADDR(0),
      O => p_0_in_0(0)
    );
\slv_reg0[0]_i_6\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wstrb_hold(0),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WSTRB(0),
      O => p_6_out
    );
\slv_reg0[15]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00100000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_4_out,
      O => p_1_in(15)
    );
\slv_reg0[1]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(1),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(1),
      O => \slv_reg0[1]_i_1_n_0\
    );
\slv_reg0[23]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00100000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in2_in,
      O => p_1_in(23)
    );
\slv_reg0[28]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(28),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(28),
      O => \slv_reg0[28]_i_1_n_0\
    );
\slv_reg0[29]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(29),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(29),
      O => \slv_reg0[29]_i_1_n_0\
    );
\slv_reg0[2]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(2),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(2),
      O => \slv_reg0[2]_i_1_n_0\
    );
\slv_reg0[30]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(30),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(30),
      O => \slv_reg0[30]_i_1_n_0\
    );
\slv_reg0[31]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00100000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in_1,
      O => p_1_in(31)
    );
\slv_reg0[31]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(31),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(31),
      O => \slv_reg0[31]_i_2_n_0\
    );
\slv_reg0[3]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(3),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(3),
      O => \slv_reg0[3]_i_1_n_0\
    );
\slv_reg0[4]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(4),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(4),
      O => \slv_reg0[4]_i_1_n_0\
    );
\slv_reg0[5]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(5),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(5),
      O => \slv_reg0[5]_i_1_n_0\
    );
\slv_reg0[6]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(6),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(6),
      O => \slv_reg0[6]_i_1_n_0\
    );
\slv_reg0_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[0]_i_2_n_0\,
      Q => \^q\(0),
      R => p_0_in
    );
\slv_reg0_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[10]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[10]\,
      R => p_0_in
    );
\slv_reg0_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[11]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[11]\,
      R => p_0_in
    );
\slv_reg0_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[12]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[12]\,
      R => p_0_in
    );
\slv_reg0_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[13]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[13]\,
      R => p_0_in
    );
\slv_reg0_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[14]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[14]\,
      R => p_0_in
    );
\slv_reg0_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[15]_i_2_n_0\,
      Q => \slv_reg0_reg_n_0_[15]\,
      R => p_0_in
    );
\slv_reg0_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => p_0_in1_in,
      Q => \slv_reg0_reg_n_0_[16]\,
      R => p_0_in
    );
\slv_reg0_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[17]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[17]\,
      R => p_0_in
    );
\slv_reg0_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[18]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[18]\,
      R => p_0_in
    );
\slv_reg0_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[19]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[19]\,
      R => p_0_in
    );
\slv_reg0_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[1]_i_1_n_0\,
      Q => \^q\(1),
      R => p_0_in
    );
\slv_reg0_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[20]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[20]\,
      R => p_0_in
    );
\slv_reg0_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[21]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[21]\,
      R => p_0_in
    );
\slv_reg0_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[22]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[22]\,
      R => p_0_in
    );
\slv_reg0_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(23),
      D => \slv_reg3[23]_i_2_n_0\,
      Q => \slv_reg0_reg_n_0_[23]\,
      R => p_0_in
    );
\slv_reg0_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg3[24]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[24]\,
      R => p_0_in
    );
\slv_reg0_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg3[25]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[25]\,
      R => p_0_in
    );
\slv_reg0_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg3[26]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[26]\,
      R => p_0_in
    );
\slv_reg0_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg3[27]_i_2_n_0\,
      Q => \slv_reg0_reg_n_0_[27]\,
      R => p_0_in
    );
\slv_reg0_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg0[28]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[28]\,
      R => p_0_in
    );
\slv_reg0_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg0[29]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[29]\,
      R => p_0_in
    );
\slv_reg0_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[2]_i_1_n_0\,
      Q => \^q\(2),
      R => p_0_in
    );
\slv_reg0_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg0[30]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[30]\,
      R => p_0_in
    );
\slv_reg0_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(31),
      D => \slv_reg0[31]_i_2_n_0\,
      Q => \slv_reg0_reg_n_0_[31]\,
      R => p_0_in
    );
\slv_reg0_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[3]_i_1_n_0\,
      Q => \^q\(3),
      R => p_0_in
    );
\slv_reg0_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[4]_i_1_n_0\,
      Q => \^q\(4),
      R => p_0_in
    );
\slv_reg0_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[5]_i_1_n_0\,
      Q => \^q\(5),
      R => p_0_in
    );
\slv_reg0_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg0[6]_i_1_n_0\,
      Q => \^q\(6),
      R => p_0_in
    );
\slv_reg0_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(0),
      D => \slv_reg1[7]_i_2_n_0\,
      Q => \slv_reg0_reg_n_0_[7]\,
      R => p_0_in
    );
\slv_reg0_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[8]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[8]\,
      R => p_0_in
    );
\slv_reg0_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => p_1_in(15),
      D => \slv_reg1[9]_i_1_n_0\,
      Q => \slv_reg0_reg_n_0_[9]\,
      R => p_0_in
    );
\slv_reg1[10]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(10),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(10),
      O => \slv_reg1[10]_i_1_n_0\
    );
\slv_reg1[11]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(11),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(11),
      O => \slv_reg1[11]_i_1_n_0\
    );
\slv_reg1[12]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(12),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(12),
      O => \slv_reg1[12]_i_1_n_0\
    );
\slv_reg1[13]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(13),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(13),
      O => \slv_reg1[13]_i_1_n_0\
    );
\slv_reg1[14]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(14),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(14),
      O => \slv_reg1[14]_i_1_n_0\
    );
\slv_reg1[15]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"10000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_4_out,
      O => \slv_reg1[15]_i_1_n_0\
    );
\slv_reg1[15]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(15),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(15),
      O => \slv_reg1[15]_i_2_n_0\
    );
\slv_reg1[15]_i_3\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wstrb_hold(1),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WSTRB(1),
      O => p_4_out
    );
\slv_reg1[23]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"10000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in2_in,
      O => \slv_reg1[23]_i_1_n_0\
    );
\slv_reg1[31]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"10000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in_1,
      O => \slv_reg1[31]_i_1_n_0\
    );
\slv_reg1[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"10000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_6_out,
      O => \slv_reg1[7]_i_1_n_0\
    );
\slv_reg1[7]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(7),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(7),
      O => \slv_reg1[7]_i_2_n_0\
    );
\slv_reg1[8]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(8),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(8),
      O => \slv_reg1[8]_i_1_n_0\
    );
\slv_reg1[9]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(9),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(9),
      O => \slv_reg1[9]_i_1_n_0\
    );
\slv_reg1_reg[0]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[0]_i_2_n_0\,
      Q => \^ps_adc_period\(0),
      S => p_0_in
    );
\slv_reg1_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[10]_i_1_n_0\,
      Q => \^ps_adc_period\(10),
      R => p_0_in
    );
\slv_reg1_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[11]_i_1_n_0\,
      Q => \^ps_adc_period\(11),
      R => p_0_in
    );
\slv_reg1_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[12]_i_1_n_0\,
      Q => \^ps_adc_period\(12),
      R => p_0_in
    );
\slv_reg1_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[13]_i_1_n_0\,
      Q => \^ps_adc_period\(13),
      R => p_0_in
    );
\slv_reg1_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[14]_i_1_n_0\,
      Q => \^ps_adc_period\(14),
      R => p_0_in
    );
\slv_reg1_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[15]_i_2_n_0\,
      Q => \^ps_adc_period\(15),
      R => p_0_in
    );
\slv_reg1_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => p_0_in1_in,
      Q => slv_reg1(16),
      R => p_0_in
    );
\slv_reg1_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[17]_i_1_n_0\,
      Q => slv_reg1(17),
      R => p_0_in
    );
\slv_reg1_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[18]_i_1_n_0\,
      Q => slv_reg1(18),
      R => p_0_in
    );
\slv_reg1_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[19]_i_1_n_0\,
      Q => slv_reg1(19),
      R => p_0_in
    );
\slv_reg1_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[1]_i_1_n_0\,
      Q => \^ps_adc_period\(1),
      R => p_0_in
    );
\slv_reg1_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[20]_i_1_n_0\,
      Q => slv_reg1(20),
      R => p_0_in
    );
\slv_reg1_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[21]_i_1_n_0\,
      Q => slv_reg1(21),
      R => p_0_in
    );
\slv_reg1_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[22]_i_1_n_0\,
      Q => slv_reg1(22),
      R => p_0_in
    );
\slv_reg1_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[23]_i_1_n_0\,
      D => \slv_reg3[23]_i_2_n_0\,
      Q => slv_reg1(23),
      R => p_0_in
    );
\slv_reg1_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg3[24]_i_1_n_0\,
      Q => slv_reg1(24),
      R => p_0_in
    );
\slv_reg1_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg3[25]_i_1_n_0\,
      Q => slv_reg1(25),
      R => p_0_in
    );
\slv_reg1_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg3[26]_i_1_n_0\,
      Q => slv_reg1(26),
      R => p_0_in
    );
\slv_reg1_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg3[27]_i_2_n_0\,
      Q => slv_reg1(27),
      R => p_0_in
    );
\slv_reg1_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg0[28]_i_1_n_0\,
      Q => slv_reg1(28),
      R => p_0_in
    );
\slv_reg1_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg0[29]_i_1_n_0\,
      Q => slv_reg1(29),
      R => p_0_in
    );
\slv_reg1_reg[2]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[2]_i_1_n_0\,
      Q => \^ps_adc_period\(2),
      S => p_0_in
    );
\slv_reg1_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg0[30]_i_1_n_0\,
      Q => slv_reg1(30),
      R => p_0_in
    );
\slv_reg1_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[31]_i_1_n_0\,
      D => \slv_reg0[31]_i_2_n_0\,
      Q => slv_reg1(31),
      R => p_0_in
    );
\slv_reg1_reg[3]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[3]_i_1_n_0\,
      Q => \^ps_adc_period\(3),
      S => p_0_in
    );
\slv_reg1_reg[4]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[4]_i_1_n_0\,
      Q => \^ps_adc_period\(4),
      S => p_0_in
    );
\slv_reg1_reg[5]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[5]_i_1_n_0\,
      Q => \^ps_adc_period\(5),
      S => p_0_in
    );
\slv_reg1_reg[6]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg0[6]_i_1_n_0\,
      Q => \^ps_adc_period\(6),
      S => p_0_in
    );
\slv_reg1_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[7]_i_1_n_0\,
      D => \slv_reg1[7]_i_2_n_0\,
      Q => \^ps_adc_period\(7),
      R => p_0_in
    );
\slv_reg1_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[8]_i_1_n_0\,
      Q => \^ps_adc_period\(8),
      R => p_0_in
    );
\slv_reg1_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg1[15]_i_1_n_0\,
      D => \slv_reg1[9]_i_1_n_0\,
      Q => \^ps_adc_period\(9),
      R => p_0_in
    );
\slv_reg2[23]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00200000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in2_in,
      O => \slv_reg2[23]_i_1_n_0\
    );
\slv_reg2[31]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00200000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in_1,
      O => \slv_reg2[31]_i_1_n_0\
    );
\slv_reg2[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00200000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_6_out,
      O => \slv_reg2[7]_i_1_n_0\
    );
\slv_reg2[9]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"00200000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_4_out,
      O => \slv_reg2[9]_i_1_n_0\
    );
\slv_reg2_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[0]_i_2_n_0\,
      Q => \^ps_ad5270_cfg_val\(0),
      R => p_0_in
    );
\slv_reg2_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[10]_i_1_n_0\,
      Q => slv_reg2(10),
      R => p_0_in
    );
\slv_reg2_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[11]_i_1_n_0\,
      Q => slv_reg2(11),
      R => p_0_in
    );
\slv_reg2_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[12]_i_1_n_0\,
      Q => slv_reg2(12),
      R => p_0_in
    );
\slv_reg2_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[13]_i_1_n_0\,
      Q => slv_reg2(13),
      R => p_0_in
    );
\slv_reg2_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[14]_i_1_n_0\,
      Q => slv_reg2(14),
      R => p_0_in
    );
\slv_reg2_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[15]_i_2_n_0\,
      Q => slv_reg2(15),
      R => p_0_in
    );
\slv_reg2_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => p_0_in1_in,
      Q => slv_reg2(16),
      R => p_0_in
    );
\slv_reg2_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[17]_i_1_n_0\,
      Q => slv_reg2(17),
      R => p_0_in
    );
\slv_reg2_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[18]_i_1_n_0\,
      Q => slv_reg2(18),
      R => p_0_in
    );
\slv_reg2_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[19]_i_1_n_0\,
      Q => slv_reg2(19),
      R => p_0_in
    );
\slv_reg2_reg[1]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[1]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(1),
      S => p_0_in
    );
\slv_reg2_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[20]_i_1_n_0\,
      Q => slv_reg2(20),
      R => p_0_in
    );
\slv_reg2_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[21]_i_1_n_0\,
      Q => slv_reg2(21),
      R => p_0_in
    );
\slv_reg2_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[22]_i_1_n_0\,
      Q => slv_reg2(22),
      R => p_0_in
    );
\slv_reg2_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[23]_i_1_n_0\,
      D => \slv_reg3[23]_i_2_n_0\,
      Q => slv_reg2(23),
      R => p_0_in
    );
\slv_reg2_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg3[24]_i_1_n_0\,
      Q => slv_reg2(24),
      R => p_0_in
    );
\slv_reg2_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg3[25]_i_1_n_0\,
      Q => slv_reg2(25),
      R => p_0_in
    );
\slv_reg2_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg3[26]_i_1_n_0\,
      Q => slv_reg2(26),
      R => p_0_in
    );
\slv_reg2_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg3[27]_i_2_n_0\,
      Q => slv_reg2(27),
      R => p_0_in
    );
\slv_reg2_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg0[28]_i_1_n_0\,
      Q => slv_reg2(28),
      R => p_0_in
    );
\slv_reg2_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg0[29]_i_1_n_0\,
      Q => slv_reg2(29),
      R => p_0_in
    );
\slv_reg2_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[2]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(2),
      R => p_0_in
    );
\slv_reg2_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg0[30]_i_1_n_0\,
      Q => slv_reg2(30),
      R => p_0_in
    );
\slv_reg2_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[31]_i_1_n_0\,
      D => \slv_reg0[31]_i_2_n_0\,
      Q => slv_reg2(31),
      R => p_0_in
    );
\slv_reg2_reg[3]\: unisim.vcomponents.FDSE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[3]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(3),
      S => p_0_in
    );
\slv_reg2_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[4]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(4),
      R => p_0_in
    );
\slv_reg2_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[5]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(5),
      R => p_0_in
    );
\slv_reg2_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg0[6]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(6),
      R => p_0_in
    );
\slv_reg2_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[7]_i_1_n_0\,
      D => \slv_reg1[7]_i_2_n_0\,
      Q => \^ps_ad5270_cfg_val\(7),
      R => p_0_in
    );
\slv_reg2_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[8]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(8),
      R => p_0_in
    );
\slv_reg2_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg2[9]_i_1_n_0\,
      D => \slv_reg1[9]_i_1_n_0\,
      Q => \^ps_ad5270_cfg_val\(9),
      R => p_0_in
    );
\slv_reg3[16]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(16),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(16),
      O => p_0_in1_in
    );
\slv_reg3[17]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(17),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(17),
      O => \slv_reg3[17]_i_1_n_0\
    );
\slv_reg3[18]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(18),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(18),
      O => \slv_reg3[18]_i_1_n_0\
    );
\slv_reg3[19]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(19),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(19),
      O => \slv_reg3[19]_i_1_n_0\
    );
\slv_reg3[20]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(20),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(20),
      O => \slv_reg3[20]_i_1_n_0\
    );
\slv_reg3[21]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(21),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(21),
      O => \slv_reg3[21]_i_1_n_0\
    );
\slv_reg3[22]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(22),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(22),
      O => \slv_reg3[22]_i_1_n_0\
    );
\slv_reg3[23]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"20000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in2_in,
      O => \slv_reg3[23]_i_1_n_0\
    );
\slv_reg3[23]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(23),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(23),
      O => \slv_reg3[23]_i_2_n_0\
    );
\slv_reg3[24]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(24),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(24),
      O => \slv_reg3[24]_i_1_n_0\
    );
\slv_reg3[25]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(25),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(25),
      O => \slv_reg3[25]_i_1_n_0\
    );
\slv_reg3[26]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(26),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(26),
      O => \slv_reg3[26]_i_1_n_0\
    );
\slv_reg3[27]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"20000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_1_in_1,
      O => \slv_reg3[27]_i_1_n_0\
    );
\slv_reg3[27]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wdata_hold(27),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WDATA(27),
      O => \slv_reg3[27]_i_2_n_0\
    );
\slv_reg3[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"20000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_6_out,
      O => \slv_reg3[7]_i_1_n_0\
    );
\slv_reg3[9]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"20000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => p_0_in_0(2),
      I2 => wr_fire,
      I3 => p_0_in_0(0),
      I4 => p_4_out,
      O => \slv_reg3[9]_i_1_n_0\
    );
\slv_reg3_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[0]_i_2_n_0\,
      Q => \^slv_reg3_reg[27]_0\(0),
      R => p_0_in
    );
\slv_reg3_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[10]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[10]\,
      R => p_0_in
    );
\slv_reg3_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[11]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[11]\,
      R => p_0_in
    );
\slv_reg3_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[12]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[12]\,
      R => p_0_in
    );
\slv_reg3_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[13]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[13]\,
      R => p_0_in
    );
\slv_reg3_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[14]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[14]\,
      R => p_0_in
    );
\slv_reg3_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[15]_i_2_n_0\,
      Q => \slv_reg3_reg_n_0_[15]\,
      R => p_0_in
    );
\slv_reg3_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => p_0_in1_in,
      Q => \^slv_reg3_reg[27]_0\(10),
      R => p_0_in
    );
\slv_reg3_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[17]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(11),
      R => p_0_in
    );
\slv_reg3_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[18]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(12),
      R => p_0_in
    );
\slv_reg3_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[19]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(13),
      R => p_0_in
    );
\slv_reg3_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[1]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(1),
      R => p_0_in
    );
\slv_reg3_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[20]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(14),
      R => p_0_in
    );
\slv_reg3_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[21]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(15),
      R => p_0_in
    );
\slv_reg3_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[22]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(16),
      R => p_0_in
    );
\slv_reg3_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[23]_i_1_n_0\,
      D => \slv_reg3[23]_i_2_n_0\,
      Q => \^slv_reg3_reg[27]_0\(17),
      R => p_0_in
    );
\slv_reg3_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg3[24]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(18),
      R => p_0_in
    );
\slv_reg3_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg3[25]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(19),
      R => p_0_in
    );
\slv_reg3_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg3[26]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(20),
      R => p_0_in
    );
\slv_reg3_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg3[27]_i_2_n_0\,
      Q => \^slv_reg3_reg[27]_0\(21),
      R => p_0_in
    );
\slv_reg3_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg0[28]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[28]\,
      R => p_0_in
    );
\slv_reg3_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg0[29]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[29]\,
      R => p_0_in
    );
\slv_reg3_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[2]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(2),
      R => p_0_in
    );
\slv_reg3_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg0[30]_i_1_n_0\,
      Q => \slv_reg3_reg_n_0_[30]\,
      R => p_0_in
    );
\slv_reg3_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[27]_i_1_n_0\,
      D => \slv_reg0[31]_i_2_n_0\,
      Q => \slv_reg3_reg_n_0_[31]\,
      R => p_0_in
    );
\slv_reg3_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[3]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(3),
      R => p_0_in
    );
\slv_reg3_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[4]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(4),
      R => p_0_in
    );
\slv_reg3_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[5]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(5),
      R => p_0_in
    );
\slv_reg3_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg0[6]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(6),
      R => p_0_in
    );
\slv_reg3_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[7]_i_1_n_0\,
      D => \slv_reg1[7]_i_2_n_0\,
      Q => \^slv_reg3_reg[27]_0\(7),
      R => p_0_in
    );
\slv_reg3_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[8]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(8),
      R => p_0_in
    );
\slv_reg3_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => \slv_reg3[9]_i_1_n_0\,
      D => \slv_reg1[9]_i_1_n_0\,
      Q => \^slv_reg3_reg[27]_0\(9),
      R => p_0_in
    );
tvg_ram_we_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000000008000000"
    )
        port map (
      I0 => p_0_in_0(1),
      I1 => \slv_reg0[31]_i_2_n_0\,
      I2 => p_0_in_0(2),
      I3 => p_0_in_0(0),
      I4 => p_1_in_1,
      I5 => ps_ad5270_cfg_valid_i_3_n_0,
      O => tvg_ram_we_i_1_n_0
    );
tvg_ram_we_i_2: unisim.vcomponents.LUT3
    generic map(
      INIT => X"B8"
    )
        port map (
      I0 => wstrb_hold(3),
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WSTRB(3),
      O => p_1_in_1
    );
tvg_ram_we_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => tvg_ram_we_i_1_n_0,
      Q => tvg_ram_we,
      R => '0'
    );
w_pending_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"888A0002888A0000"
    )
        port map (
      I0 => S_AXI_ARESETN,
      I1 => \^axi_bvalid_reg_0\,
      I2 => S_AXI_AWVALID,
      I3 => aw_pending,
      I4 => w_pending_reg_n_0,
      I5 => S_AXI_WVALID,
      O => w_pending_i_1_n_0
    );
w_pending_reg: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => '1',
      D => w_pending_i_1_n_0,
      Q => w_pending_reg_n_0,
      R => '0'
    );
\wdata_hold_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(0),
      Q => wdata_hold(0),
      R => p_0_in
    );
\wdata_hold_reg[10]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(10),
      Q => wdata_hold(10),
      R => p_0_in
    );
\wdata_hold_reg[11]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(11),
      Q => wdata_hold(11),
      R => p_0_in
    );
\wdata_hold_reg[12]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(12),
      Q => wdata_hold(12),
      R => p_0_in
    );
\wdata_hold_reg[13]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(13),
      Q => wdata_hold(13),
      R => p_0_in
    );
\wdata_hold_reg[14]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(14),
      Q => wdata_hold(14),
      R => p_0_in
    );
\wdata_hold_reg[15]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(15),
      Q => wdata_hold(15),
      R => p_0_in
    );
\wdata_hold_reg[16]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(16),
      Q => wdata_hold(16),
      R => p_0_in
    );
\wdata_hold_reg[17]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(17),
      Q => wdata_hold(17),
      R => p_0_in
    );
\wdata_hold_reg[18]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(18),
      Q => wdata_hold(18),
      R => p_0_in
    );
\wdata_hold_reg[19]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(19),
      Q => wdata_hold(19),
      R => p_0_in
    );
\wdata_hold_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(1),
      Q => wdata_hold(1),
      R => p_0_in
    );
\wdata_hold_reg[20]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(20),
      Q => wdata_hold(20),
      R => p_0_in
    );
\wdata_hold_reg[21]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(21),
      Q => wdata_hold(21),
      R => p_0_in
    );
\wdata_hold_reg[22]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(22),
      Q => wdata_hold(22),
      R => p_0_in
    );
\wdata_hold_reg[23]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(23),
      Q => wdata_hold(23),
      R => p_0_in
    );
\wdata_hold_reg[24]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(24),
      Q => wdata_hold(24),
      R => p_0_in
    );
\wdata_hold_reg[25]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(25),
      Q => wdata_hold(25),
      R => p_0_in
    );
\wdata_hold_reg[26]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(26),
      Q => wdata_hold(26),
      R => p_0_in
    );
\wdata_hold_reg[27]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(27),
      Q => wdata_hold(27),
      R => p_0_in
    );
\wdata_hold_reg[28]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(28),
      Q => wdata_hold(28),
      R => p_0_in
    );
\wdata_hold_reg[29]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(29),
      Q => wdata_hold(29),
      R => p_0_in
    );
\wdata_hold_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(2),
      Q => wdata_hold(2),
      R => p_0_in
    );
\wdata_hold_reg[30]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(30),
      Q => wdata_hold(30),
      R => p_0_in
    );
\wdata_hold_reg[31]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(31),
      Q => wdata_hold(31),
      R => p_0_in
    );
\wdata_hold_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(3),
      Q => wdata_hold(3),
      R => p_0_in
    );
\wdata_hold_reg[4]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(4),
      Q => wdata_hold(4),
      R => p_0_in
    );
\wdata_hold_reg[5]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(5),
      Q => wdata_hold(5),
      R => p_0_in
    );
\wdata_hold_reg[6]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(6),
      Q => wdata_hold(6),
      R => p_0_in
    );
\wdata_hold_reg[7]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(7),
      Q => wdata_hold(7),
      R => p_0_in
    );
\wdata_hold_reg[8]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(8),
      Q => wdata_hold(8),
      R => p_0_in
    );
\wdata_hold_reg[9]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WDATA(9),
      Q => wdata_hold(9),
      R => p_0_in
    );
\wstrb_hold[3]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"10"
    )
        port map (
      I0 => \^axi_bvalid_reg_0\,
      I1 => w_pending_reg_n_0,
      I2 => S_AXI_WVALID,
      O => w_hs
    );
\wstrb_hold_reg[0]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WSTRB(0),
      Q => wstrb_hold(0),
      R => p_0_in
    );
\wstrb_hold_reg[1]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WSTRB(1),
      Q => wstrb_hold(1),
      R => p_0_in
    );
\wstrb_hold_reg[2]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WSTRB(2),
      Q => wstrb_hold(2),
      R => p_0_in
    );
\wstrb_hold_reg[3]\: unisim.vcomponents.FDRE
     port map (
      C => S_AXI_ACLK,
      CE => w_hs,
      D => S_AXI_WSTRB(3),
      Q => wstrb_hold(3),
      R => p_0_in
    );
end STRUCTURE;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_1_sonar_axi_ctrl_0_0 is
  port (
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
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of design_1_sonar_axi_ctrl_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of design_1_sonar_axi_ctrl_0_0 : entity is "design_1_sonar_axi_ctrl_0_0,sonar_axi_ctrl,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of design_1_sonar_axi_ctrl_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of design_1_sonar_axi_ctrl_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of design_1_sonar_axi_ctrl_0_0 : entity is "sonar_axi_ctrl,Vivado 2018.3";
end design_1_sonar_axi_ctrl_0_0;

architecture STRUCTURE of design_1_sonar_axi_ctrl_0_0 is
  signal \<const0>\ : STD_LOGIC;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of S_AXI_ACLK : signal is "xilinx.com:signal:clock:1.0 S_AXI_ACLK CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of S_AXI_ACLK : signal is "XIL_INTERFACENAME S_AXI_ACLK, ASSOCIATED_BUSIF S_AXI, ASSOCIATED_RESET S_AXI_ARESETN, FREQ_HZ 100000000, PHASE 0.000, CLK_DOMAIN design_1_sys_clk, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of S_AXI_ARESETN : signal is "xilinx.com:signal:reset:1.0 S_AXI_ARESETN RST";
  attribute X_INTERFACE_PARAMETER of S_AXI_ARESETN : signal is "XIL_INTERFACENAME S_AXI_ARESETN, POLARITY ACTIVE_LOW, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of S_AXI_ARREADY : signal is "xilinx.com:interface:aximm:1.0 S_AXI ARREADY";
  attribute X_INTERFACE_INFO of S_AXI_ARVALID : signal is "xilinx.com:interface:aximm:1.0 S_AXI ARVALID";
  attribute X_INTERFACE_INFO of S_AXI_AWREADY : signal is "xilinx.com:interface:aximm:1.0 S_AXI AWREADY";
  attribute X_INTERFACE_INFO of S_AXI_AWVALID : signal is "xilinx.com:interface:aximm:1.0 S_AXI AWVALID";
  attribute X_INTERFACE_INFO of S_AXI_BREADY : signal is "xilinx.com:interface:aximm:1.0 S_AXI BREADY";
  attribute X_INTERFACE_INFO of S_AXI_BVALID : signal is "xilinx.com:interface:aximm:1.0 S_AXI BVALID";
  attribute X_INTERFACE_INFO of S_AXI_RREADY : signal is "xilinx.com:interface:aximm:1.0 S_AXI RREADY";
  attribute X_INTERFACE_PARAMETER of S_AXI_RREADY : signal is "XIL_INTERFACENAME S_AXI, DATA_WIDTH 32, PROTOCOL AXI4LITE, FREQ_HZ 100000000, ID_WIDTH 0, ADDR_WIDTH 5, AWUSER_WIDTH 0, ARUSER_WIDTH 0, WUSER_WIDTH 0, RUSER_WIDTH 0, BUSER_WIDTH 0, READ_WRITE_MODE READ_WRITE, HAS_BURST 0, HAS_LOCK 0, HAS_PROT 0, HAS_CACHE 0, HAS_QOS 0, HAS_REGION 0, HAS_WSTRB 1, HAS_BRESP 1, HAS_RRESP 1, SUPPORTS_NARROW_BURST 0, NUM_READ_OUTSTANDING 1, NUM_WRITE_OUTSTANDING 1, MAX_BURST_LENGTH 1, PHASE 0.000, CLK_DOMAIN design_1_sys_clk, NUM_READ_THREADS 4, NUM_WRITE_THREADS 4, RUSER_BITS_PER_BYTE 0, WUSER_BITS_PER_BYTE 0, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of S_AXI_RVALID : signal is "xilinx.com:interface:aximm:1.0 S_AXI RVALID";
  attribute X_INTERFACE_INFO of S_AXI_WREADY : signal is "xilinx.com:interface:aximm:1.0 S_AXI WREADY";
  attribute X_INTERFACE_INFO of S_AXI_WVALID : signal is "xilinx.com:interface:aximm:1.0 S_AXI WVALID";
  attribute X_INTERFACE_INFO of S_AXI_ARADDR : signal is "xilinx.com:interface:aximm:1.0 S_AXI ARADDR";
  attribute X_INTERFACE_INFO of S_AXI_AWADDR : signal is "xilinx.com:interface:aximm:1.0 S_AXI AWADDR";
  attribute X_INTERFACE_INFO of S_AXI_BRESP : signal is "xilinx.com:interface:aximm:1.0 S_AXI BRESP";
  attribute X_INTERFACE_INFO of S_AXI_RDATA : signal is "xilinx.com:interface:aximm:1.0 S_AXI RDATA";
  attribute X_INTERFACE_INFO of S_AXI_RRESP : signal is "xilinx.com:interface:aximm:1.0 S_AXI RRESP";
  attribute X_INTERFACE_INFO of S_AXI_WDATA : signal is "xilinx.com:interface:aximm:1.0 S_AXI WDATA";
  attribute X_INTERFACE_INFO of S_AXI_WSTRB : signal is "xilinx.com:interface:aximm:1.0 S_AXI WSTRB";
begin
  S_AXI_BRESP(1) <= \<const0>\;
  S_AXI_BRESP(0) <= \<const0>\;
  S_AXI_RRESP(1) <= \<const0>\;
  S_AXI_RRESP(0) <= \<const0>\;
GND: unisim.vcomponents.GND
     port map (
      G => \<const0>\
    );
inst: entity work.design_1_sonar_axi_ctrl_0_0_sonar_axi_ctrl
     port map (
      Q(6) => ps_ad5270_mode,
      Q(5 downto 4) => ps_adc_data_mode(1 downto 0),
      Q(3) => ps_dsp_use_sim,
      Q(2) => ps_sonar_tx_en,
      Q(1) => ps_adc_run,
      Q(0) => ps_ctrl_enable,
      S_AXI_ACLK => S_AXI_ACLK,
      S_AXI_ARADDR(2 downto 0) => S_AXI_ARADDR(4 downto 2),
      S_AXI_ARESETN => S_AXI_ARESETN,
      S_AXI_ARREADY => S_AXI_ARREADY,
      S_AXI_ARVALID => S_AXI_ARVALID,
      S_AXI_AWADDR(2 downto 0) => S_AXI_AWADDR(4 downto 2),
      S_AXI_AWREADY => S_AXI_AWREADY,
      S_AXI_AWVALID => S_AXI_AWVALID,
      S_AXI_BREADY => S_AXI_BREADY,
      S_AXI_RDATA(31 downto 0) => S_AXI_RDATA(31 downto 0),
      S_AXI_RREADY => S_AXI_RREADY,
      S_AXI_WDATA(31 downto 0) => S_AXI_WDATA(31 downto 0),
      S_AXI_WREADY => S_AXI_WREADY,
      S_AXI_WSTRB(3 downto 0) => S_AXI_WSTRB(3 downto 0),
      S_AXI_WVALID => S_AXI_WVALID,
      axi_bvalid_reg_0 => S_AXI_BVALID,
      axi_rvalid_reg_0 => S_AXI_RVALID,
      ps_ad5270_cfg_val(9 downto 0) => ps_ad5270_cfg_val(9 downto 0),
      ps_ad5270_cfg_valid => ps_ad5270_cfg_valid,
      ps_adc_period(15 downto 0) => ps_adc_period(15 downto 0),
      \slv_reg3_reg[27]_0\(21 downto 10) => tvg_ram_waddr(11 downto 0),
      \slv_reg3_reg[27]_0\(9 downto 0) => tvg_ram_wdata(9 downto 0),
      status_abs_sample(31 downto 0) => status_abs_sample(31 downto 0),
      status_tx_seq(31 downto 0) => status_tx_seq(31 downto 0),
      tvg_ram_we => tvg_ram_we
    );
end STRUCTURE;
