add log -r *

atv log -asserts -enable /fireeee_mult_tb/a_mult_latency
atv log -asserts -enable /fireeee_mult_tb/a_valid_latency

add wave /fireeee_mult_tb/a_mult_latency \
/fireeee_mult_tb/a_valid_latency

add wave -position insertpoint  \
sim:/fireeee_mult_tb/dut/clk_i \
sim:/fireeee_mult_tb/dut/data_valid_i \
sim:/fireeee_mult_tb/dut/data_i \
sim:/fireeee_mult_tb/dut/coef_i \
sim:/fireeee_mult_tb/dut/nreset_i \
sim:/fireeee_mult_tb/dut/data_valid_o \
sim:/fireeee_mult_tb/dut/mult_o

onfinish stop

run -all

coverage report -output fireeee_mult_cov_report.txt -srcfile=* -assert -directive -cvg -codeAll
