:@echo off

wsl bash -lc "xezim --simulate --wave --code-coverage -top fireeee_data_ram_ctrl_tb ../fireeee_data_ram_ctrl_tb.sv ../../../rtl/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.v"

gtkwave fireeee_data_ram_ctrl.vcd
