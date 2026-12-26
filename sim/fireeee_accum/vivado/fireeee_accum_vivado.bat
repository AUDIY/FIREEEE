call C:\AMDDesignTools\2025.2.1\Vivado\.settings64-Vivado.bat

call xvlog -sv -d SVA "../fireeee_accum_tb.sv" "../../../rtl/fireeee_accum/fireeee_accum.v"

call xelab fireeee_accum_tb -debug all -s sim_snapshot -timescale 1ns/1ps -d SVA -cc_type sbct

call xsim sim_snapshot -tclbatch fireeee_accum_vivado.tcl

call xcrg -cov_db_name fireeee_accum_cov -cov_db_dir ./coverage_db -cc_report ./coverage_report

wsl gtkwave fireeee_accum.vcd
