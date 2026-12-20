add log -r *

atv log -asserts -enable /fireeee_coef_rom_ctrl_tb/a_re_after_valid_in
atv log -asserts -enable /fireeee_coef_rom_ctrl_tb/a_re_stable_valid_in_zero
atv log -asserts -enable /fireeee_coef_rom_ctrl_tb/a_raddr_zero_after_valid_in
atv log -asserts -enable /fireeee_coef_rom_ctrl_tb/a_raddr_increment_when_valid_in_zero

add wave /fireeee_coef_rom_ctrl_tb/a_re_after_valid_in \
/fireeee_coef_rom_ctrl_tb/a_re_stable_valid_in_zero \
/fireeee_coef_rom_ctrl_tb/a_raddr_zero_after_valid_in \
/fireeee_coef_rom_ctrl_tb/a_raddr_increment_when_valid_in_zero \

add wave -position insertpoint  \
sim:/fireeee_coef_rom_ctrl_tb/dut/clk_i \
sim:/fireeee_coef_rom_ctrl_tb/dut/data_valid_i \
sim:/fireeee_coef_rom_ctrl_tb/dut/nreset_i \
sim:/fireeee_coef_rom_ctrl_tb/dut/coef_rom_re_o \
sim:/fireeee_coef_rom_ctrl_tb/dut/coef_rom_raddr_o

onfinish stop

run -all

coverage report -output fireeee_coef_rom_ctrl_cov_report.txt -srcfile=* -assert -directive -cvg -codeAll
