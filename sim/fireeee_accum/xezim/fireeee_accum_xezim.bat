:@echo off

wsl bash -lc "xezim --simulate --wave --code-coverage -DSVA -DSVA_COVERAGE -top fireeee_accum_tb ../fireeee_accum_tb.sv ../../../rtl/fireeee_accum/fireeee_accum.v"

wsl gtkwave fireeee_accum.vcd
