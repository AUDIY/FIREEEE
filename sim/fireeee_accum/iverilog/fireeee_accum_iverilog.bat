:@echo off

del /Q fireeee_accum_tb.o
del /Q fireeee_accum.vcd

iverilog -o fireeee_accum_tb.o -s fireeee_accum_tb ^
-g2012 ../fireeee_accum_tb.sv ^
../../../rtl/fireeee_accum/fireeee_accum.v

vvp fireeee_accum_tb.o

gtkwave fireeee_accum.vcd
