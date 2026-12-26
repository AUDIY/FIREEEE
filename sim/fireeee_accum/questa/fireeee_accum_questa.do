add log -r *

atv log -asserts -enable /fireeee_accum_tb/a_accum_o_reset
atv log -asserts -enable /fireeee_accum_tb/a_valid_latency
atv log -asserts -enable /fireeee_accum_tb/a_valid_o_1cycle
atv log -asserts -enable /fireeee_accum_tb/a_accum_change_with_valid_o
atv log -asserts -enable /fireeee_accum_tb/a_accum_o_stable

add wave /fireeee_accum_tb/a_accum_o_reset \
/fireeee_accum_tb/a_valid_latency \
/fireeee_accum_tb/a_valid_o_1cycle \
/fireeee_accum_tb/a_accum_change_with_valid_o \
/fireeee_accum_tb/a_accum_o_stable

add wave -position insertpoint  \
sim:/fireeee_accum_tb/dut/clk_i \
sim:/fireeee_accum_tb/dut/data_valid_i \
sim:/fireeee_accum_tb/dut/mult_i \
sim:/fireeee_accum_tb/dut/nreset_i \
sim:/fireeee_accum_tb/dut/data_valid_o \
sim:/fireeee_accum_tb/dut/accum_o

onfinish stop

run -all

coverage report -output fireeee_accum_cov_report.txt -srcfile=* -assert -directive -cvg -codeAll
