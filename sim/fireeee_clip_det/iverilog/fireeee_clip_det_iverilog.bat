:@echo off

del /Q fireeee_clip_det_tb.o
del /Q fireeee_clip_det.vcd

iverilog -o fireeee_clip_det_tb.o -s fireeee_clip_det_tb ^
-g2012 ../fireeee_clip_det_tb.sv ^
../../../rtl/fireeee_clip_det/fireeee_clip_det.v

vvp fireeee_clip_det_tb.o

gtkwave fireeee_clip_det.vcd
