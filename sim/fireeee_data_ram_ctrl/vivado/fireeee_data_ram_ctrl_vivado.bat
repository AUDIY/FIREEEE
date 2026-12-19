call C:\AMDDesignTools\2025.2.1\Vivado\.settings64-Vivado.bat

call xvlog -sv -d SVA "../fireeee_data_ram_ctrl_tb.sv" "../../../rtl/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.v"

call xelab fireeee_data_ram_ctrl_tb -debug all -s sim_snapshot -timescale 1ns/1ps -d SVA -cc_type sbct

call xsim sim_snapshot -tclbatch fireeee_data_ram_ctrl_vivado.tcl

call xcrg -cov_db_name fireeee_data_ram_ctrl_cov -cov_db_dir ./coverage_db -cc_report ./coverage_report

wsl gtkwave fireeee_data_ram_ctrl.vcd
