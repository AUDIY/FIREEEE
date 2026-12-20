call C:\AMDDesignTools\2025.2.1\Vivado\.settings64-Vivado.bat

call xvlog -sv -d SVA "../fireeee_coef_rom_ctrl_tb.sv" "../../../rtl/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl.v"

call xelab fireeee_coef_rom_ctrl_tb -debug all -s sim_snapshot -timescale 1ns/1ps -d SVA -cc_type sbct

call xsim sim_snapshot -tclbatch fireeee_coef_rom_ctrl_vivado.tcl

call xcrg -cov_db_name fireeee_coef_rom_ctrl_cov -cov_db_dir ./coverage_db -cc_report ./coverage_report

wsl gtkwave fireeee_coef_rom_ctrl.vcd
