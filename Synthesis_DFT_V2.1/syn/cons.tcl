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
# 5. Clock Transitions

####################################################################################
set REF_CLK_NAME MASTER_CLK
set REF_CLK_PER 20
set REF_CLK_SETUP_SKEW 0.2
set REF_CLK_HOLD_SKEW 0.1
set REF_CLK_LAT 0
set REF_CLK_RISE 0.05
set REF_CLK_FALL 0.05

create_clock -name $REF_CLK_NAME -period $REF_CLK_PER -waveform "0 [expr $REF_CLK_PER/2]" [get_ports HCLK]
set_clock_uncertainty -setup $REF_CLK_SETUP_SKEW [get_clocks $REF_CLK_NAME]
set_clock_uncertainty -hold $REF_CLK_HOLD_SKEW  [get_clocks $REF_CLK_NAME]
set_clock_transition -rise $REF_CLK_RISE  [get_clocks $REF_CLK_NAME]
set_clock_transition -fall $REF_CLK_FALL  [get_clocks $REF_CLK_NAME]
set_clock_latency $REF_CLK_LAT [get_clocks $REF_CLK_NAME]

set_dont_touch_network [get_clocks {MASTER_CLK}]



####################################################################################
           #########################################################
             #### Section 2 : #set input/output delay on ports ####
           #########################################################
####################################################################################
set in1_delay  [expr 0.2*$REF_CLK_PER]
set out1_delay [expr 0.2*$REF_CLK_PER]

#Constrain Input Paths
set_input_delay $in1_delay -clock MASTER_CLK [get_ports Register_File_En]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports GPIO_En]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports Timer_En]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports arbiter_WR]
	
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PADDR_B]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PWRITE_B]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PSIZE_B]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PTRANS_B]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PBURST_B]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports PWDATA_B]

set_input_delay $in1_delay -clock MASTER_CLK [get_ports GPIO_in_portA]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports GPIO_in_portB]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports GPIO_in_portC]
set_input_delay $in1_delay -clock MASTER_CLK [get_ports GPIO_in_portD]

#Constrain Output Paths
set_output_delay $out1_delay -clock MASTER_CLK [get_ports PREADY_B]
set_output_delay $out1_delay -clock MASTER_CLK [get_ports PRESP_B]
set_output_delay $out1_delay -clock MASTER_CLK [get_ports PRDATA_B]

set_output_delay $out1_delay -clock MASTER_CLK [get_ports GPIO_out_portA]
set_output_delay $out1_delay -clock MASTER_CLK [get_ports GPIO_out_portB]
set_output_delay $out1_delay -clock MASTER_CLK [get_ports GPIO_out_portC]
set_output_delay $out1_delay -clock MASTER_CLK [get_ports GPIO_out_portD]

####################################################################################
           #########################################################
                  #### Section 3 : Driving cells ####
           #########################################################
####################################################################################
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

####################################################################################
           #########################################################
                  #### Section 4 : Output load ####
           #########################################################
####################################################################################
set_load 0.5 [get_ports PREADY_B]
set_load 0.5 [get_ports PRESP_B]
set_load 0.5 [get_ports PRDATA_B]

set_load 0.5 [get_ports GPIO_out_portA]
set_load 0.5 [get_ports GPIO_out_portB]
set_load 0.5 [get_ports GPIO_out_portC]
set_load 0.5 [get_ports GPIO_out_portD]
####################################################################################
           #########################################################
                 #### Section 5 : Operating Condition ####
           #########################################################
####################################################################################

# Define the Worst Library for Max(#setup) analysis
# Define the Best Library for Min(hold) analysis
set_operating_conditions -min_library "scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c" -min "scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c" -max_library "scmetro_tsmc_cl013g_rvt_ss_1p08v_125c" -max "scmetro_tsmc_cl013g_rvt_ss_1p08v_125c"


