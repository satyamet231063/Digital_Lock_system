## Smart Digital Lock — Nexys A7 Constraints | Satyam Dubey
## Board: Nexys A7-100T (XC7A100T)

## CLOCK 100 MHz
set_property PACKAGE_PIN E3      [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0 5} [get_ports clk]

## RESET - BTNC
set_property PACKAGE_PIN N17     [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## ENTER - BTNU
set_property PACKAGE_PIN M18     [get_ports enter_btn]
set_property IOSTANDARD LVCMOS33 [get_ports enter_btn]

## PASSWORD SW3-SW0
set_property PACKAGE_PIN J15     [get_ports {password[0]}]
set_property PACKAGE_PIN L16     [get_ports {password[1]}]
set_property PACKAGE_PIN M13     [get_ports {password[2]}]
set_property PACKAGE_PIN R15     [get_ports {password[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {password[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {password[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {password[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {password[3]}]

## LED0 - UNLOCK
set_property PACKAGE_PIN H17     [get_ports unlock]
set_property IOSTANDARD LVCMOS33 [get_ports unlock]

## LED1 - ALARM
set_property PACKAGE_PIN K15     [get_ports alarm]
set_property IOSTANDARD LVCMOS33 [get_ports alarm]

## LED2 - LOCKED OUT
set_property PACKAGE_PIN J13     [get_ports locked_out]
set_property IOSTANDARD LVCMOS33 [get_ports locked_out]

## LED3-LED5 - ATTEMPT BAR
set_property PACKAGE_PIN N14     [get_ports {attempt_led[0]}]
set_property PACKAGE_PIN R18     [get_ports {attempt_led[1]}]
set_property PACKAGE_PIN V17     [get_ports {attempt_led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {attempt_led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {attempt_led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {attempt_led[2]}]

## 7-SEGMENT (active-low segments)
set_property PACKAGE_PIN T10     [get_ports {seg_display[0]}]
set_property PACKAGE_PIN R10     [get_ports {seg_display[1]}]
set_property PACKAGE_PIN K16     [get_ports {seg_display[2]}]
set_property PACKAGE_PIN K13     [get_ports {seg_display[3]}]
set_property PACKAGE_PIN P15     [get_ports {seg_display[4]}]
set_property PACKAGE_PIN T11     [get_ports {seg_display[5]}]
set_property PACKAGE_PIN L18     [get_ports {seg_display[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg_display[*]}]
