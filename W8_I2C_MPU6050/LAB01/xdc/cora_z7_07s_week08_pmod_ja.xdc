## =========================================================================
## cora_z7_07s_week08_pmod_ja.xdc
## Week 8 - GY-521 (MPU6050) plugged straight into the Pmod JA top row.
## Used together with cora_z7_07s_week08.xdc (sw4, led4).
##
## GY-521 pin order VCC GND SCL SDA XDA XCL lands on Pmod JA pins 6 5 4 3 2 1:
##   pin 6 : 3V3  <- GY-521 VCC
##   pin 5 : GND  <- GY-521 GND
##   pin 4 : SCL  <- GY-521 SCL   (Y17)
##   pin 3 : SDA  <- GY-521 SDA   (Y16)
##   pin 2 : XDA, pin 1 : XCL     (not used, left as unassigned FPGA pins)
## The GY-521 has its own pull-up resistors; PULLUP here is only a backup.
## =========================================================================
set_property -dict { PACKAGE_PIN Y17  IOSTANDARD LVCMOS33  PULLUP true } [get_ports { iic_rtl_scl_io }];
set_property -dict { PACKAGE_PIN Y16  IOSTANDARD LVCMOS33  PULLUP true } [get_ports { iic_rtl_sda_io }];
