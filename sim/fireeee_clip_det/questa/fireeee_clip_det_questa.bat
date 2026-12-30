vlib work
vdel -lib work -all
vlib work

vmap work work

vlog +cover=bcefst ../../../rtl/fireeee_clip_det/fireeee_clip_det.v
vlog -sv +define+SVA=1 +define+SVA_COVERAGE=1 ../fireeee_clip_det_tb.sv

vsim -t ns -coverage -voptargs=+acc -debugdb=+acc -assertdebug work.fireeee_clip_det_tb -do "do fireeee_clip_det_questa.do"
