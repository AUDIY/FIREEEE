add log -r *

atv log -asserts -enable /fireeee_clip_det_tb/a_valid_latency
atv log -asserts -enable /fireeee_clip_det_tb/a_valid_out_1cycle
atv log -asserts -enable /fireeee_clip_det_tb/a_data_out_change_timing
atv log -asserts -enable /fireeee_clip_det_tb/a_data_out_keep

add wave /fireeee_clip_det_tb/a_valid_latency \
/fireeee_clip_det_tb/a_valid_out_1cycle \
/fireeee_clip_det_tb/a_data_out_change_timing \
/fireeee_clip_det_tb/a_data_out_keep

add wave -position insertpoint  \
sim:/fireeee_clip_det_tb/dut/clk_i \
sim:/fireeee_clip_det_tb/dut/data_valid_i \
sim:/fireeee_clip_det_tb/dut/accum_i \
sim:/fireeee_clip_det_tb/dut/nreset_i \
sim:/fireeee_clip_det_tb/dut/data_valid_o \
sim:/fireeee_clip_det_tb/dut/data_o \
sim:/fireeee_clip_det_tb/dut/clip_det_o

onfinish stop

run -all

coverage report -output fireeee_clip_det_cov_report.txt -srcfile=* -assert -directive -cvg -codeAll
