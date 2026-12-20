:@echo off

del /Q fireeee_coef_rom_ctrl_tb.o
del /Q fireeee_coef_rom_ctrl.vcd

iverilog -o fireeee_coef_rom_ctrl_tb.o -s fireeee_coef_rom_ctrl_tb ^
-g2012 ../fireeee_coef_rom_ctrl_tb.sv ^
../../../rtl/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl.v

vvp fireeee_coef_rom_ctrl_tb.o

gtkwave fireeee_coef_rom_ctrl.vcd
