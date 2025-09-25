
########################### Define Top Module ############################
                                                   
set top_module AHB_multimaster

##################### Define Working Library Directory ######################
                                                   
define_design_lib work -path ./work

############################# Formality Setup File ##########################
                                                   
set_svf AHB_multimaster.svf

################## Design Compiler Library Files #setup ######################

puts "###########################################"
puts "#      #setting Design Libraries          #"
puts "###########################################"

#Add the path of the libraries and RTL files to the search_path variable

set PROJECT_PATH /home/IC/Si-vision/Project-AHB/Extended_Project

#lappend search_path $LIB_PATH/synopsys
lappend search_path $PROJECT_PATH/src
lappend search_path $PROJECT_PATH/src/RV32I_pipelined
lappend search_path $PROJECT_PATH/std_cells


set SSLIB "scmetro_tsmc_cl013g_rvt_ss_1p08v_125c.db"
set TTLIB "scmetro_tsmc_cl013g_rvt_tt_1p2v_25c.db"
set FFLIB "scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c.db"

## Standard Cell libraries 
set target_library [list $SSLIB $TTLIB $FFLIB]

## Standard Cell & Hard Macros libraries 
set link_library [list * $SSLIB $TTLIB $FFLIB]  

######################## Reading RTL Files #################################

puts "###########################################"
puts "#             Reading RTL Files           #"
puts "###########################################"

set file_format sverilog

read_file -format $file_format AHB_arbiter.sv
read_file -format $file_format AHB_lite_master.sv
read_file -format $file_format AHB_multimaster.sv
read_file -format $file_format AHB_slave_if.sv
read_file -format $file_format Decoder.sv
read_file -format $file_format GPIO.sv
read_file -format $file_format Multiplexor_2to1.sv
read_file -format $file_format Mux.sv
read_file -format $file_format Register_File.sv
read_file -format $file_format Rst_sync.sv
read_file -format $file_format Timer.sv

read_file -format $file_format ALU.sv
read_file -format $file_format Control_unit.sv
read_file -format $file_format Data_mem.sv
read_file -format $file_format Decode_register.sv
read_file -format $file_format Execute_register.sv
read_file -format $file_format Hazard_unit.sv
read_file -format $file_format Instruction_mem.sv
read_file -format $file_format Memory_register.sv
read_file -format $file_format Mux_2to1.sv
read_file -format $file_format Mux_3to1.sv
read_file -format $file_format PC.sv
read_file -format $file_format PC_Adder.sv
read_file -format $file_format PC_increment.sv
read_file -format $file_format Reg_file.sv
read_file -format $file_format RV32I_pipelined.sv
read_file -format $file_format Sign_extend.sv
read_file -format $file_format Write_back_register.sv

###################### Defining toplevel ###################################

current_design $top_module

#################### Liniking All The Design Parts #########################
puts "###############################################"
puts "######## Liniking All The Design Parts ########"
puts "###############################################"

link 

#################### Liniking All The Design Parts #########################
puts "###############################################"
puts "######## checking design consistency ##########"
puts "###############################################"

check_design >> reports/check_design.rpt

#################### Define Design Constraints #########################
puts "###############################################"
puts "############ Design Constraints #### ##########"
puts "###############################################"

source -echo ./cons.tcl

###################### Mapping and optimization ########################
puts "###############################################"
puts "########## Mapping & Optimization #############"
puts "###############################################"

compile 

##################### Close Formality Setup file ###########################

set_svf -off

#############################################################################
# Write out files
#############################################################################

write_file -format verilog -hierarchy -output netlists/$top_module.ddc
write_file -format verilog -hierarchy -output netlists/$top_module.v
write_sdf  sdf/$top_module.sdf
write_sdc  -nosplit sdc/$top_module.sdc

####################### reporting ##########################################

report_area -hierarchy > reports/area.rpt
report_power -hierarchy > reports/power.rpt
report_timing -delay_type min -max_paths 20 > reports/hold.rpt
report_timing -delay_type max -max_paths 20 > reports/setup.rpt
report_clock -attributes > reports/clocks.rpt
report_constraint -all_violators -nosplit > reports/constraints.rpt

#gui_start

#exit
