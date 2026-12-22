# fireeee_mult
Multiplier

## File list
|File name|Description|
|:-|:-|
|[fireeee_mult.v](../../rtl/fireeee_mult/fireeee_mult.v)|Verilog module|
|[fireeee_mult_tb.sv](../../sim/fireeee_mult/fireeee_mult_tb.sv)|SystemVerilog testbench (w/o Constraint random)|
|[fireeee_mult_tb_constraint.sv](../../sim/fireeee_mult/fireeee_mult_tb_constraint.sv)|SystemVerilog testbench (w/ Constraint random)|
|[fireeee_mult_iverilog.bat](../../sim/fireeee_mult/iverilog/fireeee_mult_iverilog.bat)|[Icarus Verilog](https://github.com/steveicarus/iverilog) simulation example script|
|[fireeee_mult_questa.bat](../../sim/fireeee_mult/questa/fireeee_mult_questa.bat)|[Questa - Altera FPGA Starter Edition](https://www.altera.com/products/software-tools/quartus-prime/questa) simulation example script|
|[fireeee_mult_verilator.bat](../../sim/fireeee_mult/verilator/fireeee_mult_verilator.bat)|[Verilator](https://github.com/verilator/verilator) simulation example script|
|[fireeee_mult_vivado.bat](../../sim/fireeee_mult/vivado/fireeee_mult_vivado.bat)|[Vivado simulator](https://www.amd.com/ja/products/software/adaptive-socs-and-fpgas/vivado.html) simulation example script|
|[fireeee_mult_xezim.bat](../../sim/fireeee_mult/xezim/fireeee_mult_xezim.bat)|[Xezim](https://github.com/aionhw/xezim) simulation example script|
|[fireeee_mult.sby](../../formal/fireeee_mult/fireeee_mult.sby)|[SBY](https://github.com/YosysHQ/sby) formal property checking configuration file|

## Parameters
|Parameter|Description|
|:-|:-|
|IN_DATA_WIDTH|Input data bit width|
|COEF_WIDTH|Filter coefficient bit width|
|IN_REG_DEPTH|Input pipeline register depth|
|OUT_REG_DEPTH|Output pipeline register depth|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clock signal|
|data_valid_i|Data input valid signal|
|data_i [IN_DATA_WIDTH-1:0]|Data input signal|
|coef_i [COEF_WIDTH-1:0]|Filter coefficient signal|
|nreset_i|Synchronous Reset signal (active LOW)|

### Output
|Port|Description|
|:-|:-|
|data_valid_o|Data valid signal for accumulation|
|mult_o [IN_DATA_WIDTH+COEF_WIDTH-1:0]|Muliplied data signal|

## Block diagram
### Summary
![fireeee_mult_summary](./fig/fireeee_mult_summary.png)

### Detailed
![fireeee_mult_detail](./fig/fireeee_mult_detail.png)

## Timing chart
![fireeee_mult_timing](./fig/fireeee_mult_timing.png)

## Module description
- The input data (`data_i`) and FIR filter coefficient (`coef_i`) are multiplied, and the result is output on `mult_o`.
- At least one stage of input and output registers is provided before and after the multiplier, respectively.
- The data valid flag (`data_valid_i`) is delayed by the total number of input and output register stages and output on `data_valid_o`.
