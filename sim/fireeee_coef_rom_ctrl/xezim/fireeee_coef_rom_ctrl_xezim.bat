:@echo off

wsl bash -lc "xezim --simulate --wave --code-coverage -DSVA -DFUNCTIONAL_COVERAGE -top fireeee_coef_rom_ctrl_tb ../fireeee_coef_rom_ctrl_tb.sv ../../../rtl/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl.v"

wsl gtkwave fireeee_coef_rom_ctrl.vcd
