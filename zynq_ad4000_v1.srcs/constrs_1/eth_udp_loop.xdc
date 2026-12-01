
#------------------------------系统时钟和复位-----------------------------------
create_clock -period 20.000 -name sys_clk [get_ports sys_clk]
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports sys_clk]
set_property -dict {PACKAGE_PIN T19 IOSTANDARD LVCMOS33} [get_ports sys_rst_n]

#-----------------------------------以太网-----------------------------------------
create_clock -period 8.000 -name eth_rxc [get_ports eth_rxc]

# Independent board clocks: all crossings use synchronizers or asynchronous FIFOs.
set_clock_groups -asynchronous -group [get_clocks sys_clk] -group [get_clocks eth_rxc]
set_property -dict {PACKAGE_PIN G17 IOSTANDARD LVCMOS33} [get_ports eth_rst_n]
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports eth_rxc]
set_property -dict {PACKAGE_PIN M18 IOSTANDARD LVCMOS33} [get_ports eth_rx_ctl]
set_property -dict {PACKAGE_PIN M15 IOSTANDARD LVCMOS33} [get_ports {eth_rxd[0]}]
set_property -dict {PACKAGE_PIN M17 IOSTANDARD LVCMOS33} [get_ports {eth_rxd[1]}]
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports {eth_rxd[2]}]
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports {eth_rxd[3]}]

set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS33} [get_ports eth_txc]
set_property -dict {PACKAGE_PIN G14 IOSTANDARD LVCMOS33} [get_ports eth_tx_ctl]
set_property -dict {PACKAGE_PIN J16 IOSTANDARD LVCMOS33} [get_ports {eth_txd[0]}]
set_property -dict {PACKAGE_PIN G18 IOSTANDARD LVCMOS33} [get_ports {eth_txd[1]}]
set_property -dict {PACKAGE_PIN K16 IOSTANDARD LVCMOS33} [get_ports {eth_txd[2]}]
set_property -dict {PACKAGE_PIN J15 IOSTANDARD LVCMOS33} [get_ports {eth_txd[3]}]

#-----------------------------------双路 ADC 接口----------------------------------
# ADC 1
set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33} [get_ports adc1_cnv]
set_property -dict {PACKAGE_PIN G15 IOSTANDARD LVCMOS33} [get_ports adc1_sck]
set_property -dict {PACKAGE_PIN K14 IOSTANDARD LVCMOS33} [get_ports adc1_sdi]
set_property -dict {PACKAGE_PIN J14 IOSTANDARD LVCMOS33} [get_ports adc1_sdo]

# ADC 2
set_property -dict {PACKAGE_PIN F17 IOSTANDARD LVCMOS33} [get_ports adc2_cnv]
set_property -dict {PACKAGE_PIN D18 IOSTANDARD LVCMOS33} [get_ports adc2_sck]
set_property -dict {PACKAGE_PIN E17 IOSTANDARD LVCMOS33} [get_ports adc2_sdi]
set_property -dict {PACKAGE_PIN A20 IOSTANDARD LVCMOS33} [get_ports adc2_sdo]

# AD5270
set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports ad5270_sync_n]
set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports ad5270_sclk]
set_property -dict {PACKAGE_PIN J19 IOSTANDARD LVCMOS33} [get_ports ad5270_din]


# Sonar TX
set_property -dict {PACKAGE_PIN P14 IOSTANDARD LVCMOS33} [get_ports sonar_tx_p]
set_property -dict {PACKAGE_PIN P16 IOSTANDARD LVCMOS33} [get_ports sonar_tx_n]

