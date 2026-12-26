vlib work
vdel -lib work -all
vlib work

vmap work work

vlog +cover=bcefst ../../../rtl/fireeee_accum/fireeee_accum.v
vlog -sv +define+SVA=1 +define+SVA_COVERAGE=1 ../fireeee_accum_tb.sv

vsim -t ns -coverage -voptargs=+acc -debugdb=+acc -assertdebug work.fireeee_accum_tb -do "do fireeee_accum_questa.do"
