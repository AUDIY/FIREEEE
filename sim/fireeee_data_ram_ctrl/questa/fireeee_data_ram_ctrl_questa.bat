vlib work
vdel -lib work -all
vlib work

vmap work work

vlog +cover=bcefst ../../../rtl/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.v
vlog -sv +define+SVA=1 +define+FUNCTIONAL_COVERAGE=1 ../fireeee_data_ram_ctrl_tb.sv

vsim -t ns -coverage -voptargs=+acc -debugdb=+acc -assertdebug work.fireeee_data_ram_ctrl_tb -do "do fireeee_data_ram_ctrl_questa.do"
