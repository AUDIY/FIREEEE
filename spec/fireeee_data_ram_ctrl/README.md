# fireeee_data_ram_ctrl
Input data RAM controller.

## File list
|File name|Description|
|:-|:-|
|[fireeee_data_ram_ctrl.v](../../rtl/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.v)|Verilog module|
|[fireeee_data_ram_ctrl_tb.sv](../../sim/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl_tb.sv)|SystemVerilog testbench|
|[fireeee_data_ram_ctrl_iverilog.bat](../../sim/fireeee_data_ram_ctrl/iverilog/fireeee_data_ram_ctrl_iverilog.bat)|[Icarus Verilog](https://github.com/steveicarus/iverilog) simulation example script|
|[fireeee_data_ram_ctrl_questa.bat](../../sim/fireeee_data_ram_ctrl/questa/fireeee_data_ram_ctrl_questa.bat)|[Questa - Altera FPGA Starter Edition](https://www.altera.com/products/software-tools/quartus-prime/questa) simulation example script|
|[fireeee_data_ram_ctrl_verilator.bat](../../sim/fireeee_data_ram_ctrl/verilator/fireeee_data_ram_ctrl_verilator.bat)|[Verilator](https://github.com/verilator/verilator) simulation example script|
|[fireeee_data_ram_ctrl_vivado.bat](../../sim/fireeee_data_ram_ctrl/vivado/fireeee_data_ram_ctrl_vivado.bat)|[Vivado simulator](https://www.amd.com/ja/products/software/adaptive-socs-and-fpgas/vivado.html) simulation example script|
|[fireeee_data_ram_ctrl_xezim.bat](../../sim/fireeee_data_ram_ctrl/xezim/fireeee_data_ram_ctrl_xezim.bat)|[Xezim](https://github.com/aionhw/xezim) simulation example script|
|[fireeee_data_ram_ctrl.sby](../../formal/fireeee_data_ram_ctrl/fireeee_data_ram_ctrl.sby)|[SBY](https://github.com/YosysHQ/sby) formal property checking configuration file|

## Paremeters
|Parameter|Description|
|:-|:-|
|DATA_RAM_ADDR_WIDTH|Data RAM address width|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clock signal|
|data_valid_i|Data input valid signal|
|nreset_i|Synchronous reset signal (Active LOW)|

### Output
|Port|Description|
|:-|:-|
|data_ram_we_o|Write enable signal|
|data_ram_waddr_o [DATA_RAM_ADDR_WIDTH-1:0]|Write address signal|
|data_ram_re_o|Read enable signal|
|data_ram_raddr_o [DATA_RAM_ADDR_WIDTH-1:0]|Read address signal|
|data_valid_o|Data valid signal for filtered output|

## Block diagram
![fireeee_data_ram_ctrl_summary](./fig/fireeee_data_ram_ctrl_summary.png)

## Timing chart
### Oversample ratio = 1
![fireeee_data_ram_ctrl_timing](./fig/fireeee_data_ram_ctrl.png)

### Oversample ratio = 2
![fireeee_data_ram_ctrl_timing2](./fig/fireeee_data_ram_ctrl2.png)

## Module description
- A toggle of the input data valid flag `data_valid_i` is used as an event to update the write address `data_ram_waddr_o`, write enable `data_ram_we_o`, read address `data_ram_raddr_o`, read enable `data_ram_re_o`, and output data valid flag `data_valid_o`.
- The write enable `data_ram_we_o` is asserted one cycle after the input data valid flag `data_valid_i` toggles.
- The write address `data_ram_waddr_o` is updated at the same time the write enable `data_ram_we_o` is asserted.
- The write enable `data_ram_we_o` and write address `data_ram_waddr_o` are updated at the input data rate—that is, in response to updates of the input data valid flag `data_valid_i`.
- The read enable `data_ram_re_o` is asserted except when the write address `data_ram_waddr_o` and read address `data_ram_raddr_o` point to the same location while the write enable `data_ram_we_o` is active. It remains asserted at all times except immediately after reset.
- When the input data valid flag `data_valid_i` is asserted, the read address `data_ram_raddr_o` points to the address immediately following the write address `data_ram_waddr_o`. It then increments by one on each clock cycle.
- The output data valid flag `data_valid_o` is toggled to 1 when the read address `data_ram_raddr_o` points to the address immediately following the write address `data_ram_waddr_o`.
