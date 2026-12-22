:@echo off

wsl bash -lc "xezim --simulate --wave --code-coverage -DSVA -DSVA_COVERAGE -DFUNCTIONAL_COVERAGE -top fireeee_mult_tb ../fireeee_mult_tb.sv ../../../rtl/fireeee_mult/fireeee_mult.v"

wsl gtkwave fireeee_mult.vcd
