# =============================================================================
# build_lab08_reference.tcl - W8 reference build (AXI IIC + MPU6050 + System ILA)
#
#   vivado -mode batch -source build_lab08_reference.tcl
#
# Builds, from nothing, the same result as chapter 1 done by hand:
#   1. project mpu_i2c: ZYNQ7 PS (board preset, M_AXI_GP0) + axi_iic_0
#      (board interface Custom, port iic_rtl -> Pmod JA pin 4 SCL / pin 3 SDA,
#      100 kHz) + axi_gpio_0
#      (ch1 = 4 inputs sw4, ch2 = 4 outputs led4 - same as week 7)
#   2. Connection Automation for both S_AXI ports
#   3. Debug on the axi_iic_0 IIC interface -> System ILA, depth 65536
#   4. xdc, bitstream (+ .ltx), design_1_wrapper.xsa (bitstream included)
#
# Vivado fails on non-ASCII or long paths. If this script sits under such a
# path (the course repo is under ...\문서\GitHub\...), it builds in
# C:/vivado_w8 instead. Set W8_BUILD_DIR to use another location.
# Run it from PowerShell or cmd (from Git Bash create_bd_design can fail).
# =============================================================================

set here [file normalize [file dirname [info script]]]
set xdc  [file normalize $here/xdc/cora_z7_07s_week08.xdc]

# GY-521 plugged into the Pmod JA top row (default, as in the textbook).
#   set W8_I2C_PMOD=JB      -> Pmod JB top row
#   set W8_I2C_PMOD=SHIELD  -> shield SCL/SDA (P16/P15) via board interface shield_i2c
set pmod ja
if {[info exists ::env(W8_I2C_PMOD)]} {
    set pmod [string tolower $::env(W8_I2C_PMOD)]
    if {$pmod ni {ja jb shield}} { error "W8_I2C_PMOD must be JA, JB or SHIELD" }
}
if {$pmod eq "shield"} {
    set pmod ""
    puts "I2C ON SHIELD (shield_i2c)"
} else {
    set xdc_pmod [file normalize $here/xdc/cora_z7_07s_week08_pmod_$pmod.xdc]
    puts "I2C ON PMOD: $pmod ($xdc_pmod)"
}

if {[info exists ::env(W8_BUILD_DIR)]} {
    set root [file normalize $::env(W8_BUILD_DIR)]
} elseif {[regexp {[^\x00-\x7F]} $here]} {
    set root C:/vivado_w8
    puts "NOTE: '$here' contains non-ASCII characters - building in $root"
} else {
    set root $here/build
}
file mkdir $root
puts "BUILD DIR: $root"

# ---- 1. project, PS, AXI IIC, AXI GPIO (W8_S1 1.5 - 1.6)
create_project mpu_i2c $root/vivado_prj/mpu_i2c -part xc7z007sclg400-1 -force
set_property board_part digilentinc.com:cora-z7-07s:part0:1.1 [current_project]

create_bd_design design_1
create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 \
    -config {make_external "FIXED_IO, DDR" apply_board_preset "1" Master "Disable" Slave "Disable"} \
    [get_bd_cells processing_system7_0]

create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_0
if {$pmod eq ""} {
    set_property -dict [list \
        CONFIG.IIC_BOARD_INTERFACE {shield_i2c} \
        CONFIG.IIC_FREQ_KHZ {100}] [get_bd_cells axi_iic_0]
} else {
    set_property -dict [list \
        CONFIG.IIC_BOARD_INTERFACE {Custom} \
        CONFIG.IIC_FREQ_KHZ {100}] [get_bd_cells axi_iic_0]
}

create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_0
set_property -dict [list \
    CONFIG.C_ALL_INPUTS {1}    CONFIG.C_GPIO_WIDTH {4} \
    CONFIG.C_IS_DUAL {1} \
    CONFIG.C_ALL_OUTPUTS_2 {1} CONFIG.C_GPIO2_WIDTH {4}] [get_bd_cells axi_gpio_0]

# ---- 2. Connection Automation (W8_S1 1.6)
if {$pmod eq ""} {
    apply_bd_automation -rule xilinx.com:bd_rule:board \
        -config {Board_Interface {shield_i2c ( Shield I2C ) } Manual_Source {Auto}} \
        [get_bd_intf_pins axi_iic_0/IIC]
} else {
    # Board Interface = Custom -> port iic_rtl -> wrapper ports iic_rtl_scl_io, iic_rtl_sda_io
    apply_bd_automation -rule xilinx.com:bd_rule:board \
        -config {Board_Interface {Custom} Manual_Source {Auto}} \
        [get_bd_intf_pins axi_iic_0/IIC]
}
apply_bd_automation -rule xilinx.com:bd_rule:axi4 \
    -config {Clk_master {Auto} Clk_slave {Auto} Clk_xbar {Auto} Master {/processing_system7_0/M_AXI_GP0} Slave {/axi_iic_0/S_AXI} ddr_seg {Auto} intc_ip {New AXI Interconnect} master_apm {0}} \
    [get_bd_intf_pins axi_iic_0/S_AXI]
apply_bd_automation -rule xilinx.com:bd_rule:axi4 \
    -config {Clk_master {Auto} Clk_slave {Auto} Clk_xbar {Auto} Master {/processing_system7_0/M_AXI_GP0} Slave {/axi_gpio_0/S_AXI} ddr_seg {Auto} intc_ip {/ps7_0_axi_periph} master_apm {0}} \
    [get_bd_intf_pins axi_gpio_0/S_AXI]
make_bd_pins_external -name sw4  [get_bd_pins axi_gpio_0/gpio_io_i]
make_bd_pins_external -name led4 [get_bd_pins axi_gpio_0/gpio2_io_o]

# ---- 3. System ILA on the IIC interface (W8_S1 1.7)
set iic_net [get_bd_intf_nets -of_objects [get_bd_intf_pins axi_iic_0/IIC]]
puts "DEBUG IIC NET: $iic_net"
set_property HDL_ATTRIBUTE.DEBUG true $iic_net
apply_bd_automation -rule xilinx.com:bd_rule:debug -dict [list \
    $iic_net {CLK_SRC "/processing_system7_0/FCLK_CLK0" SYSTEM_ILA "Auto"}]
set ila [get_bd_cells -filter {VLNV =~ *system_ila*}]
set_property CONFIG.C_DATA_DEPTH {65536} $ila

validate_bd_design
save_bd_design
puts "BD CELLS: [lsort [get_bd_cells]]"
puts "BD PORTS: [lsort [get_bd_intf_ports]] [lsort [get_bd_ports {sw4* led4*}]]"
puts "ILA: $ila  SLOTS=[get_property CONFIG.C_NUM_MONITOR_SLOTS $ila]  DEPTH=[get_property CONFIG.C_DATA_DEPTH $ila]"
foreach seg [get_bd_addr_segs -of_objects [get_bd_addr_spaces processing_system7_0/Data]] {
    puts "ADDRESS: $seg  [get_property OFFSET $seg]  RANGE: [get_property RANGE $seg]"
}

# ---- 4. wrapper, xdc, bitstream, xsa (W8_S1 1.8)
add_files -norecurse [make_wrapper -files [get_files design_1.bd] -top]
add_files -fileset constrs_1 -norecurse $xdc
if {$pmod ne ""} { add_files -fileset constrs_1 -norecurse $xdc_pmod }
update_compile_order -fileset sources_1

launch_runs synth_1 -jobs 8
wait_on_run synth_1
open_run synth_1
set unplaced [get_ports -filter {PACKAGE_PIN == "" && DIRECTION != INOUT}]
puts "UNPLACED PORTS: [llength $unplaced] $unplaced"
foreach p [get_ports -filter {NAME =~ shield_i2c* || NAME =~ iic_*}] {
    puts "I2C PORT: $p  [get_property PACKAGE_PIN $p]"
}
close_design

launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1
puts "IMPL: [get_property STATUS [get_runs impl_1]]"
puts "WNS: [get_property STATS.WNS [get_runs impl_1]]"
open_run impl_1
report_utilization -file $root/util.txt
close_design
puts "LTX: [glob -nocomplain $root/vivado_prj/mpu_i2c/mpu_i2c.runs/impl_1/*.ltx]"

write_hw_platform -fixed -include_bit -force $root/vivado_prj/mpu_i2c/design_1_wrapper.xsa
puts "XSA: $root/vivado_prj/mpu_i2c/design_1_wrapper.xsa"
