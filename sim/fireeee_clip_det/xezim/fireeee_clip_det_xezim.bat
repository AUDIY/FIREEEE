:@echo off

wsl bash -lc "XEZIM_RAND_DIAG=1 xezim --simulate --wave --code-coverage -DSVA -DSVA_COVERAGE -DFUNCTIONAL_COVERAGE -top fireeee_clip_det_tb ../fireeee_clip_det_tb.sv ../../../rtl/fireeee_clip_det/fireeee_clip_det.v"

wsl gtkwave fireeee_clip_det.vcd
