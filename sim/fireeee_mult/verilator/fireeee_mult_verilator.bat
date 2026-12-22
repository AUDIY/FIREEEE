:@echo off

wsl verilator --cc --binary --timing --hierarchical --trace --trace-coverage ^
--trace-params --trace-structs --trace-underscore --coverage -j 0 --no-sched-zero-delay ^
-Wno-TIMESCALEMOD -Wno-WIDTHTRUNC -DSVA=1 --no-stop-fail -DSVA_COVERAGE=1 -DFUNCTIONAL_COVERAGE=1 ^
-I../../../rtl/fireeee_mult ^
../fireeee_mult_tb_constraint.sv

wsl ./obj_dir/Vfireeee_mult_tb_constraint

wsl gtkwave fireeee_mult.vcd

wsl verilator_coverage --annotate ./coverage --annotate-all --annotate-min 1 ^
--annotate-points --write-info ./coverage/coverage.info ./coverage.dat

wsl verilator_coverage --report summary,hier ./coverage.dat | wsl tee ./coverage/fireeee_mult_cov_report.txt
