
########################### Define Top Module ############################
                                                   
set top_module AHB_multimaster_DFT

##################### Define Working Library Directory ######################
                                                   
define_design_lib work -path ./work

################## Design Compiler Library Files #setup ######################

puts "###########################################"
puts "#      #setting Design Libraries           #"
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
read_file -format $file_format AHB_multimaster_DFT.sv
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

#################### Linking All The Design Parts #########################
puts "###############################################"
puts "######## Linking All The Design Parts ########"
puts "###############################################"

link 

#################### Linking All The Design Parts #########################
puts "###############################################"
puts "######## checking design consistency ##########"
puts "###############################################"

check_design

############################### Path groups ################################
puts "###############################################"
puts "################ Path groups ##################"
puts "###############################################"

group_path -name INREG -from [all_inputs]
group_path -name REGOUT -to [all_outputs]
group_path -name INOUT -from [all_inputs] -to [all_outputs]

#################### Define Design Constraints #########################
puts "###############################################"
puts "############ Design Constraints #### ##########"
puts "###############################################"

source -echo ./cons.tcl

#################### Archirecture Scan Chains #########################
puts "###############################################"
puts "############ Configure scan chains ############"
puts "###############################################"

set_scan_configuration -clock_mixing no_mix  \
                       -style multiplexed_flip_flop \
                       -replace true -max_length 100  

###################### Mapping and optimization ########################
puts "###############################################"
puts "########## Mapping & Optimization #############"
puts "###############################################"

#test_ready compile
compile -scan

################################################################### 
# Setting Test Timing Variables
################################################################### 

# Preclock Measure Protocol (default protocol)
set test_default_period 100
set test_default_delay 0
set test_default_bidir_delay 0
set test_default_strobe 20
set test_default_strobe_width 0

########################## Define DFT Signals ##########################

set_dft_signal -port [get_ports scan_clk]  -type ScanClock   -view existing_dft  -timing {30 60}
set_dft_signal -port [get_ports scan_rst]  -type Reset       -view existing_dft  -active_state 0
set_dft_signal -port [get_ports scan_mode] -type Constant    -view existing_dft  -active_state 1 
set_dft_signal -port [get_ports scan_mode] -type TestMode    -view spec          -active_state 1 
set_dft_signal -port [get_ports scan_en]   -type ScanEnable  -view spec     	 -active_state 1   -usage scan
set_dft_signal -port [get_ports scan_in]   -type ScanDataIn  -view spec 
set_dft_signal -port [get_ports scan_out]  -type ScanDataOut -view spec  

############################# Create Test Protocol #######################
                                           
create_test_protocol

###################### Pre-DFT Design Rule Checking #######################

dft_drc -verbose

############################# Preview DFT ##############################

preview_dft -show scan_summary

############################# Insert DFT ##############################

insert_dft
compile -scan -incremental

###################### Design Rule Checking #######################

dft_drc -verbose -coverage_estimate

#############################################################################
# Write out files
#############################################################################

report_area -hierarchy > reports_CA1/area_.rpt
report_power -hierarchy > reports_CA1/power.rpt
report_timing -delay_type min -max_paths 20 > reports_CA1/hold.rpt
report_timing -delay_type max -max_paths 20 > reports_CA1/setup.rpt
report_clock -attributes > reports_CA1/clocks.rpt
report_constraint -all_violators -nosplit > reports_CA1/constraints.rpt

################# starting graphical user interface #######################

#gui_start

exit
