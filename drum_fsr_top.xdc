## 100 mhz clock
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## center button = reset
set_property PACKAGE_PIN U18 [get_ports btnC]
set_property IOSTANDARD LVCMOS33 [get_ports btnC]

## i2s to max98357a on pmod ja: ja1 = bclk, ja2 = lrclk, ja3 = din
set_property PACKAGE_PIN J1 [get_ports i2s_bclk]
set_property PACKAGE_PIN L2 [get_ports i2s_lrclk]
set_property PACKAGE_PIN J2 [get_ports i2s_din]
set_property IOSTANDARD LVCMOS33 [get_ports {i2s_bclk i2s_lrclk i2s_din}]

## jxadc
## pin 1/7  = J3/K3 = XA1 (vaux6)  = OUT C = fsr3 = tom
## pin 2/8  = L3/M3 = XA2 (vaux14) = OUT D = fsr4 = hi-hat
## pin 3/9  = M2/M1 = XA3 (vaux7)  = OUT A = fsr1 = kick
## pin 4/10 = N2/N1 = XA4 (vaux15) = OUT B = fsr2 = snare
set_property PACKAGE_PIN J3 [get_ports vauxp6]
set_property PACKAGE_PIN K3 [get_ports vauxn6]
set_property PACKAGE_PIN L3 [get_ports vauxp14]
set_property PACKAGE_PIN M3 [get_ports vauxn14]
set_property PACKAGE_PIN M2 [get_ports vauxp7]
set_property PACKAGE_PIN M1 [get_ports vauxn7]
set_property PACKAGE_PIN N2 [get_ports vauxp15]
set_property PACKAGE_PIN N1 [get_ports vauxn15]
set_property IOSTANDARD LVCMOS33 [get_ports {vauxp6 vauxn6 vauxp7 vauxn7 vauxp14 vauxn14 vauxp15 vauxn15}]
