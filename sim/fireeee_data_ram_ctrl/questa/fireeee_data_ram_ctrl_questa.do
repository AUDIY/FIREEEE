add log -r *

atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_we_after_valid_in
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_waddr_update_with_we
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_we_pulse_1cycle
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_waddr_keep_when_we_zero
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_re_always_enable
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_raddr_value_when_valid_in
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_raddr_increment_when_valid_out_zero
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_data_valid_out_condition
atv log -asserts -enable /fireeee_data_ram_ctrl_tb/a_data_valid_o_pulse_1cycle

add wave /fireeee_data_ram_ctrl_tb/a_we_after_valid_in \
/fireeee_data_ram_ctrl_tb/a_waddr_update_with_we \
/fireeee_data_ram_ctrl_tb/a_we_pulse_1cycle \
/fireeee_data_ram_ctrl_tb/a_waddr_keep_when_we_zero \
/fireeee_data_ram_ctrl_tb/a_re_always_enable \
/fireeee_data_ram_ctrl_tb/a_raddr_value_when_valid_in \
/fireeee_data_ram_ctrl_tb/a_raddr_increment_when_valid_out_zero \
/fireeee_data_ram_ctrl_tb/a_data_valid_out_condition \
/fireeee_data_ram_ctrl_tb/a_data_valid_o_pulse_1cycle

add wave -position insertpoint  \
sim:/fireeee_data_ram_ctrl_tb/dut/clk_i \
sim:/fireeee_data_ram_ctrl_tb/dut/data_valid_i \
sim:/fireeee_data_ram_ctrl_tb/dut/nreset_i \
sim:/fireeee_data_ram_ctrl_tb/dut/data_ram_we_o \
sim:/fireeee_data_ram_ctrl_tb/dut/data_ram_waddr_o \
sim:/fireeee_data_ram_ctrl_tb/dut/data_ram_re_o \
sim:/fireeee_data_ram_ctrl_tb/dut/data_ram_raddr_o \
sim:/fireeee_data_ram_ctrl_tb/dut/data_valid_o

onfinish stop

run -all

coverage report -output fireeee_data_ram_ctrl_cov_report.txt -srcfile=* -assert -directive -cvg -codeAll
