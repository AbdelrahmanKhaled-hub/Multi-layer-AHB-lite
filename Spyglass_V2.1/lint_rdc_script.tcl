# Create a specific project (will overwrite if exists)
new_project AHB_lite_lint_rdc -force /home/ICer/Desktop/Multilayer_AHB_lite/spyglass

# Read all SystemVerilog files
read_file -type hdl /home/ICer/Desktop/Multilayer_AHB_lite/src/*.sv
read_file -type hdl /home/ICer/Desktop/Multilayer_AHB_lite/src/RV32I_pipelined/*.sv

# Enable SystemVerilog parsing
set_option enableSV yes

# Adding constraints file of SGDC
read_file -type sgdc /home/ICer/Desktop/Multilayer_AHB_lite/spyglass/multilayer_AHB_lite.sgdc

# Adding Waiver files of AWL
read_file -type awl /home/ICer/Desktop/Multilayer_AHB_lite/spyglass/waiver_file.awl



# Set the top-level module
set_option top AHB_multimaster

# Compile synthesis
compile_design -force

# Set incremental check and run linting goal
foreach goal {lint/lint_rtl rdc/rdc_verify_struct} {
current_goal $goal
set_goal_option report_incr_messages yes
run_goal
}

# Save project
save_project -force /home/ICer/Desktop/Multilayer_AHB_lite/spyglass/AHB_lite_lint_rdc

# Exit SpyGlass
#exit -save


