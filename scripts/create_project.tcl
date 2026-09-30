# Run: vivado -mode batch -source scripts/create_project.tcl
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
create_project lenet5 [file join $root build vivado] -part xc7a200tsbv484-3
set rtl_files [glob [file join $root rtl *.v]]
add_files -norecurse $rtl_files
# The existing .v files use unpacked arrays, so enable SystemVerilog parsing.
set_property file_type SystemVerilog [get_files $rtl_files]
add_files -norecurse [glob [file join $root data *_weight.hex]]
add_files -fileset sim_1 -norecurse [file join $root tb Tb_Lenet5_Top.v]
add_files -fileset sim_1 -norecurse [file join $root data input_image_7.hex]
add_files -fileset constrs_1 -norecurse [file join $root constraints timing.xdc]
set_property top Lenet5_Top [get_filesets sources_1]
set_property top Tb_Lenet5_Top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "Project created in build/vivado. Open lenet5.xpr to simulate or synthesize."
