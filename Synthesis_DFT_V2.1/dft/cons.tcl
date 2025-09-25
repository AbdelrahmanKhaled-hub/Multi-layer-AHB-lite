####################################################################################
# Constraints
# ----------------------------------------------------------------------------
#
# 0. Design Compiler variables
#
# 1. Master Clock Definitions
#
# 2. Generated Clock Definitions
#
# 3. Clock Uncertainties
#
# 4. Clock Latencies 
#
# 5. Clock Relationships
#
# 6. #set input/output delay on ports
#
# 7. Driving cells
#
# 8. Output load

####################################################################################
           #########################################################
                  #### Section 0 : DC Variables ####
           #########################################################
#################################################################################### 

# Prevent assign statements in the generated netlist (must be applied before compile command)
set_fix_multiple_port_nets -all -buffer_constants -feedthroughs

#################################################################################### 
           #########################################################
                  #### Section 1 : Clock Definition ####
           #########################################################
#################################################################################### 
# 1. Master Clock Definitions 
# 2. Generated Clock Definitions
# 3. Clock Latencies
# 4. Clock Uncertainties
# 4. Clock Transitions
####################################################################################

set CLK_NAME CLK
set CLK_PER 100
set CLK_SETUP_SKEW 0.2
set CLK_HOLD_SKEW 0.1
set CLK_LAT 0
set CLK_RISE 0.1
set CLK_FALL 0.1

create_clock -name $CLK_NAME -period $CLK_PER -waveform "0 [expr $CLK_PER/2]" [get_ports HCLK]
set_clock_uncertainty -setup $CLK_SETUP_SKEW [get_clocks $CLK_NAME]
set_clock_uncertainty -hold $CLK_HOLD_SKEW  [get_clocks $CLK_NAME]
set_clock_transition -rise $CLK_RISE  [get_clocks $CLK_NAME]
set_clock_transition -fall $CLK_FALL  [get_clocks $CLK_NAME]
set_clock_latency $CLK_LAT [get_clocks $CLK_NAME]

set DFT_CLK_NAME DFTCLK
set DFT_CLK_PER 1000
set DFT_CLK_SETUP_SKEW 0.2
set DFT_CLK_HOLD_SKEW 0.1
set DFT_CLK_LAT 0
set DFT_CLK_RISE 0.1
set DFT_CLK_FALL 0.1

create_clock -name $DFT_CLK_NAME -period $DFT_CLK_PER -waveform "0 [expr $DFT_CLK_PER/2]" [get_ports scan_clk]
set_clock_uncertainty -setup $DFT_CLK_SETUP_SKEW [get_clocks $DFT_CLK_NAME]
set_clock_uncertainty -hold $CLK_HOLD_SKEW  [get_clocks $DFT_CLK_NAME]
set_clock_transition -rise $DFT_CLK_RISE  [get_clocks $DFT_CLK_NAME]
set_clock_transition -fall $DFT_CLK_FALL  [get_clocks $DFT_CLK_NAME]
set_clock_latency $DFT_CLK_LAT [get_clocks $DFT_CLK_NAME]

set_dont_touch_network "$CLK_NAME $DFT_CLK_NAME"

####################################################################################
           #########################################################
                  #### Section 2 : Clocks Relationships ####
           #########################################################
####################################################################################

set_clock_groups -asynchronous -group [get_clocks "$CLK_NAME"]     \
                               -group [get_clocks "$DFT_CLK_NAME"] 

####################################################################################
           #########################################################
             #### Section 3 : #set input/output delay on ports ####
           #########################################################
####################################################################################

set in1_delay  [expr 0.2*$CLK_PER]
set out1_delay [expr 0.2*$CLK_PER]

set in2_delay  [expr 0.2*$DFT_CLK_PER]
set out2_delay [expr 0.2*$DFT_CLK_PER]

#Constrain Input Paths
set_input_delay $in1_delay -clock $CLK_NAME [get_ports Register_File_En]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports GPIO_En]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports Timer_En]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports arbiter_WR]
	
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PADDR_B]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PWRITE_B]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PSIZE_B]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PTRANS_B]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PBURST_B]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports PWDATA_B]

set_input_delay $in1_delay -clock $CLK_NAME [get_ports GPIO_in_portA]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports GPIO_in_portB]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports GPIO_in_portC]
set_input_delay $in1_delay -clock $CLK_NAME [get_ports GPIO_in_portD]

#Constrain Scan Input Paths
set_input_delay $in2_delay -clock $DFT_CLK_NAME [get_port scan_mode]
set_input_delay $in2_delay -clock $DFT_CLK_NAME [get_port scan_in]
set_input_delay $in2_delay -clock $DFT_CLK_NAME [get_port scan_en]

#Constrain Output Paths
set_output_delay $out1_delay -clock $CLK_NAME [get_ports PREADY_B]
set_output_delay $out1_delay -clock $CLK_NAME [get_ports PRESP_B]
set_output_delay $out1_delay -clock $CLK_NAME [get_ports PRDATA_B]

set_output_delay $out1_delay -clock $CLK_NAME [get_ports GPIO_out_portA]
set_output_delay $out1_delay -clock $CLK_NAME [get_ports GPIO_out_portB]
set_output_delay $out1_delay -clock $CLK_NAME [get_ports GPIO_out_portC]
set_output_delay $out1_delay -clock $CLK_NAME [get_ports GPIO_out_portD]

#Constrain Scan Output Paths
set_output_delay $out2_delay -clock $DFT_CLK_NAME [get_port scan_out]

####################################################################################
           #########################################################
                  #### Section 4 : Driving cells ####
           #########################################################
####################################################################################

#functional ports
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports Register_File_En]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports GPIO_En]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports Timer_En]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports arbiter_WR]

set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PADDR_B]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PWRITE_B]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PSIZE_B]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PTRANS_B]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PBURST_B]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports PWDATA_B]

set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports GPIO_in_portA]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports GPIO_in_portB]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports GPIO_in_portC]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M  -pin Y [get_ports GPIO_in_portD]

#scan ports
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M -pin Y [get_port scan_mode]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M -pin Y [get_port scan_in]
set_driving_cell -library scmetro_tsmc_cl013g_rvt_ss_1p08v_125c -lib_cell BUFX2M -pin Y [get_port scan_en]


####################################################################################
           #########################################################
                  #### Section 5 : Output load ####
           #########################################################
####################################################################################

#functional ports
set_load 0.5 [get_ports PREADY_B]
set_load 0.5 [get_ports PRESP_B]
set_load 0.5 [get_ports PRDATA_B]

set_load 0.5 [get_ports GPIO_out_portA]
set_load 0.5 [get_ports GPIO_out_portB]
set_load 0.5 [get_ports GPIO_out_portC]
set_load 0.5 [get_ports GPIO_out_portD]

#scan ports
set_load 0.5  [get_port scan_out]

####################################################################################
           #########################################################
                 #### Section 6 : Operating Condition ####
           #########################################################
####################################################################################

# Define the Worst Library for Max(#setup) analysis
# Define the Best Library for Min(hold) analysis

set_operating_conditions -min_library "scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c" \
 		         -min "scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c" \
			 -max_library "scmetro_tsmc_cl013g_rvt_ss_1p08v_125c" \
			 -max "scmetro_tsmc_cl013g_rvt_ss_1p08v_125c"


####################################################################################
           #########################################################
                  #### Section 7 : wireload Model ####
           #########################################################
####################################################################################

####################################################################################
           #########################################################
                  #### Section 8 : Case Analysis ####
           #########################################################
####################################################################################

set_case_analysis 1 [get_port scan_mode]

####################################################################################



