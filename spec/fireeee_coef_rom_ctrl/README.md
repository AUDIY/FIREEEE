# fireeee_coef_rom_ctrl
Filter coefficient ROM controller

## File list
|File name|Description|
|:-|:-|
|[fireeee_coef_rom_ctrl.v]()|Verilog module|
|[fireeee_coef_rom_ctrl_tb.sv]()|SystemVerilog testbench|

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
