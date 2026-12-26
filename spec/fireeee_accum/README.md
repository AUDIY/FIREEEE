# fireeee_accum
Accumulator

## File list
|File name|Description|
|:-|:-|
|[fireeee_accum.v](../../rtl/fireeee_accum/fireeee_accum.v)|Verilog module|
|[fireeee_accum_tb.sv](../../sim/fireeee_accum/fireeee_accum_tb.sv)|SystemVerilog testbench|
|[fireeee_accum_iverilog.bat](../../sim/fireeee_accum/iverilog/fireeee_accum_iverilog.bat)|[Icarus Verilog](https://github.com/steveicarus/iverilog) simulation example script|
|[fireeee_accum_questa.bat](../../sim/fireeee_accum/questa/fireeee_accum_questa.bat)|[Questa - Altera FPGA Starter Edition](https://www.altera.com/products/software-tools/quartus-prime/questa) simulation example script|
|[fireeee_accum_verilator.bat](../../sim/fireeee_accum/verilator/fireeee_accum_verilator.bat)|[Verilator](https://github.com/verilator/verilator) simulation example script|
|[fireeee_accum_vivado.bat](../../sim/fireeee_accum/vivado/fireeee_accum_vivado.bat)|[Vivado simulator](https://www.amd.com/ja/products/software/adaptive-socs-and-fpgas/vivado.html) simulation example script|
|[fireeee_accum_xezim.bat](../../sim/fireeee_accum/xezim/fireeee_accum_xezim.bat)|[Xezim](https://github.com/aionhw/xezim) simulation example script|
|[fireeee_accum.sby](../../formal/fireeee_accum/fireeee_accum.sby)|[SBY](https://github.com/YosysHQ/sby) formal property checking configuration file|

## Parameters
|Parameter|Description|
|:-|:-|
|IN_DATA_WIDTH|Input data bit width|
|COEF_WIDTH|Filter coefficient bit width|
|COEF_ROM_ADDR_WIDTH|Filter coefficient ROM address width|
|IN_REG_DEPTH|Input pipeline register depth|
|OUT_REG_DEPTH|Output pipeline register depth|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clock signal|
|data_valid_i|Data input valid signal|
|mult_i [IN_DATA_WIDTH+COEF_WIDTH-1:0]|Multiplied data input signal|
|nreset_i|Synchronous reset signal (Active LOW)|

### Output
|Port|Description|
|:-|:-|
|data_valid_o|Data output valid signal|
|accum_o [IN_DATA_WIDTH+COEF_WIDTH+COEF_ROM_ADDR_WIDTH-1:0]|Data output signal|

## Block diagram
### Summary
![fireeee_accum_summary](./fig/fireeee_accum_summary.png)

### Detail
![fireeee_accum_detail](./fig/fireeee_accum_detail.png)

## Timing chart
![fireeee_accum_timing](./fig/fireeee_accum_timing.png)

## Module description
- Accumulate the input data (`mult_i`) once per clock cycle from the rising edge of the input data valid signal (`data_valid_i`) until its next rising edge.
- A one-clock-cycle delay occurs where the accumulated result is held.
- Because the input and output registers each have at least one stage, the minimum latency from the rising edge of data_valid_i to the rising edge of the output data valid signal (`data_valid_o`) is three clock cycles.
- The latency until `data_valid_o` goes high is calculated as `IN_REG_DEPTH + OUT_REG_DEPTH + 1`. `IN_REG_DEPTH` and `OUT_REG_DEPTH` are each integers greater than or equal to 1.
- Each time `data_valid_o` goes high, it remains high for one clock cycle.
- The output data (`accum_o`) is updated on the same transition of `data_valid_o` from 1'b0 to 1'b1.
- The value of accum_o is held when `data_valid_o` transitions from 1'b1 to 1'b0 and while `data_valid_o` is 1'b0.
