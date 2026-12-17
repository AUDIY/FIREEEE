# fireeee_clip_det
Output data clip detection

## File list
|File name|Description|
|:-|:-|
|[fireeee_clip_det.v]()|Verilog module|
|[fireeee_clip_det_tb.sv]()|SystemVerilog testbench|

## Parameters
|Parameter|Description|
|:-|:-|
|IN_DATA_WIDTH|Input data bit width|
|COEF_WIDTH|Filter coefficient bit width|
|COEF_DEPTH|Filter length|

## Port definition
### Input
|Port|Description|
|:-|:-|
|clk_i|Clock signal|
|data_valid_i|Data input valid signal|
|accum_i [IN_DATA_WIDTH+COEF_WIDTH+$clog2(COEF_DEPTH)-1:0]|Data input signal|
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
TBD
