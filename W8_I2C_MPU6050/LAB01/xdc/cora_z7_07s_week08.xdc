## =========================================================================
## cora_z7_07s_week08.xdc
## Week 8 - Cora Z7-07S + shield breadboard + GY-521 (MPU6050)
##
## The switches and LEDs are the same 8 pins as weeks 4-7. The I2C pins
## (CK_SCL = P16, CK_SDA = P15) come from the board interface "shield_i2c"
## chosen in the AXI IIC configuration, so they need no lines in this file.
##
## Wiring on the shield breadboard:
##   sw4[3:0]  -> shield digital pins 13,12,11,10  (same as week 7)
##   led4[3:0] -> shield digital pins 8,6,4,2      (same as week 7)
##   GY-521 VCC -> shield 3V3,  GND -> shield GND
##   GY-521 SCL -> shield SCL,  SDA -> shield SDA
##   GY-521 AD0, INT, XDA, XCL  -> not connected
## =========================================================================

## -------------------------------------------------------------------------
## axi_gpio_0 channel 1 (input) - shield DIP switches, sw4[3:0]
## -------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN U15  IOSTANDARD LVCMOS33 } [get_ports { sw4[0] }];
set_property -dict { PACKAGE_PIN K18  IOSTANDARD LVCMOS33 } [get_ports { sw4[1] }];
set_property -dict { PACKAGE_PIN J18  IOSTANDARD LVCMOS33 } [get_ports { sw4[2] }];
set_property -dict { PACKAGE_PIN G15  IOSTANDARD LVCMOS33 } [get_ports { sw4[3] }];

## -------------------------------------------------------------------------
## axi_gpio_0 channel 2 (output) - shield LEDs, led4[3:0]
## -------------------------------------------------------------------------
set_property -dict { PACKAGE_PIN T14  IOSTANDARD LVCMOS33 } [get_ports { led4[0] }];
set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports { led4[1] }];
set_property -dict { PACKAGE_PIN R17  IOSTANDARD LVCMOS33 } [get_ports { led4[2] }];
set_property -dict { PACKAGE_PIN N18  IOSTANDARD LVCMOS33 } [get_ports { led4[3] }];
