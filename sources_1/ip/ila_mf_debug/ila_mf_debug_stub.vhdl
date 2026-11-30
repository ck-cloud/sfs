-- Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
-- Date        : Thu Sep 17 10:58:05 2026
-- Host        : t68XM running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode synth_stub
--               c:/Users/ck/Desktop/personl/fpag_word/zynq_ad4000_v10/zynq_ad4000_v1.srcs/sources_1/ip/ila_mf_debug/ila_mf_debug_stub.vhdl
-- Design      : ila_mf_debug
-- Purpose     : Stub declaration of top-level module interface
-- Device      : xc7a100tfgg484-2
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ila_mf_debug is
  Port ( 
    clk : in STD_LOGIC;
    probe0 : in STD_LOGIC_VECTOR ( 0 to 0 );
    probe1 : in STD_LOGIC_VECTOR ( 0 to 0 );
    probe2 : in STD_LOGIC_VECTOR ( 6 downto 0 );
    probe3 : in STD_LOGIC_VECTOR ( 0 to 0 );
    probe4 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    probe5 : in STD_LOGIC_VECTOR ( 15 downto 0 );
    probe6 : in STD_LOGIC_VECTOR ( 17 downto 0 );
    probe7 : in STD_LOGIC_VECTOR ( 17 downto 0 );
    probe8 : in STD_LOGIC_VECTOR ( 34 downto 0 );
    probe9 : in STD_LOGIC_VECTOR ( 34 downto 0 );
    probe10 : in STD_LOGIC_VECTOR ( 43 downto 0 );
    probe11 : in STD_LOGIC_VECTOR ( 43 downto 0 )
  );

end ila_mf_debug;

architecture stub of ila_mf_debug is
attribute syn_black_box : boolean;
attribute black_box_pad_pin : string;
attribute syn_black_box of stub : architecture is true;
attribute black_box_pad_pin of stub : architecture is "clk,probe0[0:0],probe1[0:0],probe2[6:0],probe3[0:0],probe4[15:0],probe5[15:0],probe6[17:0],probe7[17:0],probe8[34:0],probe9[34:0],probe10[43:0],probe11[43:0]";
attribute X_CORE_INFO : string;
attribute X_CORE_INFO of stub : architecture is "ila,Vivado 2018.3";
begin
end;
