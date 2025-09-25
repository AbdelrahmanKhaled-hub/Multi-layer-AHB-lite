mkdir -p reports_CA1
mkdir -p sdf_dft_CA1
mkdir -p sdc_CA1
mkdir -p netlists_CA1
mkdir -p log_CA1

dc_shell -f dft_script.tcl | tee log_CA1/dft.log
