:@echo off

del /Q fireeee_mult_tb.o
del /Q fireeee_mult.vcd

iverilog -o fireeee_mult_tb.o -s fireeee_mult_tb ^
-g2012 ../fireeee_mult_tb.sv ^
../../../rtl/fireeee_mult/fireeee_mult.v

vvp fireeee_mult_tb.o

gtkwave fireeee_mult.vcd
