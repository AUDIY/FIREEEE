# fireeee_coef_rom_ctrl
Filter coefficient ROM controller

## File list
|File name|Description|
|:-|:-|
|[fireeee_coef_rom_ctrl.v](../../rtl/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl.v)|Verilog module|
|[fireeee_coef_rom_ctrl_tb.sv](../../sim/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl_tb.sv)|SystemVerilog testbench|
|[fireeee_coef_rom_ctrl_iverilog.bat](../../sim/fireeee_coef_rom_ctrl/iverilog/fireeee_coef_rom_ctrl_iverilog.bat)|[Icarus Verilog](https://github.com/steveicarus/iverilog) simulation example script|
|[fireeee_coef_rom_ctrl_questa.bat](../../sim/fireeee_coef_rom_ctrl/questa/fireeee_coef_rom_ctrl_questa.bat)|[Questa - Altera FPGA Starter Edition](https://www.altera.com/products/software-tools/quartus-prime/questa) simulation example script|
|[fireeee_coef_rom_ctrl_verilator.bat](../../sim/fireeee_coef_rom_ctrl/verilator/fireeee_coef_rom_ctrl_verilator.bat)|[Verilator](https://github.com/verilator/verilator) simulation example script|
|[fireeee_coef_rom_ctrl_vivado.bat](../../sim/fireeee_coef_rom_ctrl/vivado/fireeee_coef_rom_ctrl_vivado.bat)|[Vivado simulator](https://www.amd.com/ja/products/software/adaptive-socs-and-fpgas/vivado.html) simulation example script|
|[fireeee_coef_rom_ctrl_xezim.bat](../../sim/fireeee_coef_rom_ctrl/xezim/fireeee_coef_rom_ctrl_xezim.bat)|[Xezim](https://github.com/aionhw/xezim) simulation example script|
|[fireeee_coef_rom_ctrl.sby](../../formal/fireeee_coef_rom_ctrl/fireeee_coef_rom_ctrl.sby)|[SBY](https://github.com/YosysHQ/sby) formal property checking configuration file|

## Parameters
|Parameter|Description|
|:-|:-|
|COEF_ROM_ADDR_WIDTH|Coefficient ROM address width|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clck signal|
|data_valid_i|Data input valid signal|
|nreset_i|Synchronous reset signal (Active LOW)|

### Output
|Port|Description|
|:-|:-|
|coef_rom_re_o|Read enable signal|
|coef_rom_raddr_o [COEF_ROM_ADDR_WIDTH-1:0]|Read address signal|

## Block diagram
![fireeee_coef_rom_ctrl_summary](./fig/fireeee_coef_rom_ctrl_summary.png)

## Timing chart
![fireeee_coef_rom_ctrl_summary](./fig/fireeee_coef_rom_ctrl_timing.png)

## Module description
- The read enable (`coef_rom_re_o`) and read address (`coef_rom_raddr_o`) are updated whenever the input data valid flag (`data_valid_i`) toggles.
- Under the current specification, the read enable (`coef_rom_re_o`) remains high at all times except during reset. After reset, it is asserted one clock cycle after the input data valid flag (`data_valid_i`) toggles.
- When the input data valid flag (`data_valid_i`) is asserted, the read address (`coef_rom_raddr_o`) points to the starting address and then increments by one on each subsequent clock cycle.
