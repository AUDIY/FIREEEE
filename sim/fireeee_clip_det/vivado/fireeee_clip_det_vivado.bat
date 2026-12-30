call C:\AMDDesignTools\2025.2.1\Vivado\.settings64-Vivado.bat

call xvlog -sv -d SVA -d FUNCTIONAL_COVERAGE "../fireeee_clip_det_tb_constraint.sv" "../../../rtl/fireeee_clip_det/fireeee_clip_det.v"

call xelab fireeee_clip_det_tb_constraint -debug all -s sim_snapshot -timescale 1ns/1ps -d SVA -d SVA_COVERAGE -d FUNCTIONAL_COVERAGE -cc_type sbct

call xsim sim_snapshot -tclbatch fireeee_clip_det_vivado.tcl

call xcrg -cov_db_name fireeee_clip_det_cov -cov_db_dir ./coverage_db -cc_report ./coverage_report

wsl gtkwave fireeee_clip_det_constraint.vcd
