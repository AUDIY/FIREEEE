:@echo off

del /Q fireeee_data_ram_ctrl_tb.o
del /Q fireeee_data_ram_ctrl.vcd

iverilog -o fireeee_data_ram_ctrl_tb.o -s fireeee_data_ram_ctrl_tb ^
-g2012 ../fireeee_data_ram_ctrl_tb.sv ^
../../../rtl/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.v

vvp fireeee_data_ram_ctrl_tb.o

gtkwave fireeee_data_ram_ctrl.vcd
