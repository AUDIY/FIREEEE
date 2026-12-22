vlib work
vdel -lib work -all
vlib work

vmap work work

vlog +cover=bcefst ../../../rtl/fireeee_mult/fireeee_mult.v
vlog -sv +define+SVA=1 +define+SVA_COVERAGE=1 ../fireeee_mult_tb.sv

vsim -t ns -coverage -voptargs=+acc -debugdb=+acc -assertdebug work.fireeee_mult_tb -do "do fireeee_mult_questa.do"
