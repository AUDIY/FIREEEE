:@echo off

wsl verilator --cc --binary --timing --hierarchical --trace --trace-coverage ^
--trace-params --trace-structs --trace-underscore --coverage -j 0 --no-sched-zero-delay ^
-Wno-TIMESCALEMOD -DSVA=1 --no-stop-fail -DFUNCTIONAL_COVERAGE=1 ^
-I../../../rtl/fireeee_coef_rom_ctrl ^
../fireeee_coef_rom_ctrl_tb.sv

wsl ./obj_dir/Vfireeee_coef_rom_ctrl_tb

wsl gtkwave fireeee_coef_rom_ctrl.vcd

wsl verilator_coverage --annotate ./coverage --annotate-all --annotate-min 1 ^
--annotate-points --write-info ./coverage/coverage.info ./coverage.dat

wsl verilator_coverage --report summary,hier ./coverage.dat | wsl tee ./coverage/fireeee_coef_rom_ctrl_cov_report.txt
