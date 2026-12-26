:@echo off

wsl verilator --cc --binary --timing --hierarchical --trace --trace-coverage ^
--trace-params --trace-structs --trace-underscore --coverage -j 0 --no-sched-zero-delay ^
-Wno-TIMESCALEMOD -DSVA=1 --no-stop-fail -DSVA_COVERAGE=1 ^
-I../../../rtl/fireeee_accum ^
../fireeee_accum_tb.sv

wsl ./obj_dir/Vfireeee_accum_tb

wsl gtkwave fireeee_accum.vcd

wsl verilator_coverage --annotate ./coverage --annotate-all --annotate-min 1 ^
--annotate-points --write-info ./coverage/coverage.info ./coverage.dat

wsl verilator_coverage --report summary,hier ./coverage.dat | wsl tee ./coverage/fireeee_accum_cov_report.txt
