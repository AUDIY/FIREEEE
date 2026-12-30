# fireeee_clip_det
Output data clip detection

## File list
|File name|Description|
|:-|:-|
|[fireeee_clip_det.v](../../rtl/fireeee_clip_det/fireeee_clip_det.v)|Verilog module|
|[fireeee_clip_det_tb.sv](../../sim/fireeee_clip_det/fireeee_clip_det_tb.sv)|SystemVerilog testbench (w/o Constraint random)|
|[fireeee_clip_det_tb_constraint.sv](../../sim/fireeee_clip_det/fireeee_clip_det_tb_constraint.sv)|SystemVerilog testbench (w/ Constraint random)|
|[fireeee_clip_det_iverilog.bat](../../sim/fireeee_clip_det/iverilog/fireeee_clip_det_iverilog.bat)|[Icarus Verilog](https://github.com/steveicarus/iverilog) simulation example script|
|[fireeee_clip_det_questa.bat](../../sim/fireeee_clip_det/questa/fireeee_clip_det_questa.bat)|[Questa - Altera FPGA Starter Edition](https://www.altera.com/products/software-tools/quartus-prime/questa) simulation example script|
|[fireeee_clip_det_verilator.bat](../../sim/fireeee_clip_det/verilator/fireeee_clip_det_verilator.bat)|[Verilator](https://github.com/verilator/verilator) simulation example script|
|[fireeee_clip_det_vivado.bat](../../sim/fireeee_clip_det/vivado/fireeee_clip_det_vivado.bat)|[Vivado simulator](https://www.amd.com/ja/products/software/adaptive-socs-and-fpgas/vivado.html) simulation example script|
|[fireeee_clip_det_xezim.bat](../../sim/fireeee_clip_det/xezim/fireeee_clip_det_xezim.bat)|[Xezim](https://github.com/aionhw/xezim) simulation example script|
|[fireeee_clip_det.sby](../../formal/fireeee_clip_det/fireeee_clip_det.sby)|[SBY](https://github.com/YosysHQ/sby) formal property checking configuration file|

## Parameters
|Parameter|Description|
|:-|:-|
|IN_DATA_WIDTH|Input data bit width|
|COEF_WIDTH|Filter coefficient bit width|
|COEF_ROM_ADDR_WIDTH|Coefficient ROM address width|
|OUT_DATA_WIDTH|Output data bit width|
|CLIP_DET_EN|Full-scaling & Clip detection enable|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clock signal|
|data_valid_i|Data input valid signal|
|accum_i [IN_DATA_WIDTH+COEF_WIDTH+COEF_ROM_ADDR_WIDTH-1:0]|Data input signal|
|nreset_i|Synchronous reset signal (Active LOW)|

### Output
|Port|Description|
|:-|:-|
|data_valid_o|Data output valid signal|
|data_o [IN_DATA_WIDTH+COEF_WIDTH-1:0]|Output data|
|clip_det_o|Clip detection|

## Block diagram
![fireeee_clip_det_summary](./fig/fireeee_clip_det_summary.png)

## Timing chart
![fireeee_clip_det_timing](./fig/fireeee_clip_det_timing.png)

## Module description
- When `CLIP_DET_EN` = `1'b1`, amplify the approximately −6 dB signal level after filtering to 0 dB. This preserves the input signal amplitude, but may clip components such as true peaks.
- For the filtered data, if the upper two bits of the least significant `IN_DATA_WIDTH` + `COEF_WIDTH` bits have the same value (`2'b00` or `2'b11`), pass the desired output bits through unchanged.
- If those upper two bits have different values (`2'b01` or `2'b10`), clip the desired output bit range to the maximum or minimum two’s-complement value.
- When the two-bit value is `2'b01`, set the output to the maximum two’s-complement value (MSB = 1, all other bits = 0). When it is `2'b10`, set the output to the minimum two’s-complement value (MSB = 0, all other bits = 1).
- When clipping occurs, toggle `clip_det_o` from `1'b0` to `1'b1`.
- When `CLIP_DET_EN` = `1'b0`, output the approximately −6 dB signal level produced after filtering. This leaves enough headroom to accommodate true-peak components.
- Toggle `data_valid_o` one cycle after `data_valid_i` transitions from `1'b0` to `1'b1`.
- `data_valid_o` remains asserted for one cycle.
- The output data `data_o` changes at the same time as `data_valid_o` is asserted.
- While `data_valid_o` is `1'b0`, the output data `data_o` is held constant.
