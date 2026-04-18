## ============================================================
##  basys3_pins.xdc
##  Constraints for Digital Library Due Date Reminder System
##  Digilent Basys 3 (Xilinx Artix-7 XC7A35T)
## ============================================================

## Clock (100 MHz)
set_property PACKAGE_PIN W5     [get_ports clk]
set_property IOSTANDARD  LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset / Buttons (active HIGH on Basys 3)
set_property PACKAGE_PIN U18    [get_ports btnC]
set_property IOSTANDARD  LVCMOS33 [get_ports btnC]

set_property PACKAGE_PIN W19    [get_ports btnL]
set_property IOSTANDARD  LVCMOS33 [get_ports btnL]

set_property PACKAGE_PIN T17    [get_ports btnR]
set_property IOSTANDARD  LVCMOS33 [get_ports btnR]

set_property PACKAGE_PIN T18    [get_ports btnU]
set_property IOSTANDARD  LVCMOS33 [get_ports btnU]

## Switches
set_property PACKAGE_PIN V17    [get_ports {sw[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[0]}]
set_property PACKAGE_PIN V16    [get_ports {sw[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[1]}]
set_property PACKAGE_PIN W16    [get_ports {sw[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[2]}]
set_property PACKAGE_PIN W17    [get_ports {sw[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[3]}]
set_property PACKAGE_PIN W15    [get_ports {sw[4]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[4]}]
set_property PACKAGE_PIN V15    [get_ports {sw[5]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[5]}]
set_property PACKAGE_PIN W14    [get_ports {sw[6]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[6]}]
set_property PACKAGE_PIN W13    [get_ports {sw[7]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[7]}]

## 7-Segment Display - Segments (active LOW, common anode)
set_property PACKAGE_PIN W7     [get_ports {seg[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[0]}]
set_property PACKAGE_PIN W6     [get_ports {seg[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[1]}]
set_property PACKAGE_PIN U8     [get_ports {seg[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8     [get_ports {seg[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5     [get_ports {seg[4]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[4]}]
set_property PACKAGE_PIN V5     [get_ports {seg[5]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[5]}]
set_property PACKAGE_PIN U7     [get_ports {seg[6]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[6]}]

## 7-Segment Display - Anodes (active LOW)
set_property PACKAGE_PIN U2     [get_ports {an[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {an[0]}]
set_property PACKAGE_PIN U4     [get_ports {an[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {an[1]}]
set_property PACKAGE_PIN V4     [get_ports {an[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {an[2]}]
set_property PACKAGE_PIN W4     [get_ports {an[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {an[3]}]

## LEDs
set_property PACKAGE_PIN U16    [get_ports {led[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[0]}]
set_property PACKAGE_PIN E19    [get_ports {led[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[1]}]
set_property PACKAGE_PIN U19    [get_ports {led[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[2]}]
set_property PACKAGE_PIN V19    [get_ports {led[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[3]}]
set_property PACKAGE_PIN W18    [get_ports {led[4]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[4]}]
set_property PACKAGE_PIN U15    [get_ports {led[5]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[5]}]

## Buzzer - Pmod JA pin 1
set_property PACKAGE_PIN J1     [get_ports {ja_buzzer}]
set_property IOSTANDARD  LVCMOS33 [get_ports {ja_buzzer}]
