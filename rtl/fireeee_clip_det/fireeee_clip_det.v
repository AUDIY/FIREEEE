/*-----------------------------------------------------------------------------
* fireeee_clip_det.v
*
*   Full-scale output clip detector
*
* Version: 0.05
* Author : AUDIY
* Date   : 2026/12/30
*
* Port
*   Input
*       clk_i       : Clock
*       data_valid_i: Data valid 
*       accum_i     : Accumlated data
*       nreset_i    : Synchronous reset (Active LOW)
*
*   Output
*       data_valid_o: Data valid for filtered output
*       data_o      : Data
*       clip_det_o  : Clip flag
*
* Parameter
*       IN_DATA_WIDTH      : Input data bit width
*       COEF_WIDTH         : Coefficient bit width
*       COEF_ROM_ADDR_WIDTH: Coefficient ROM address width
*       OUT_DATA_WIDTH     : Output data bit width
*       CLIP_DET_EN        : Full-scaling & Clip detection enable
*
*
* License under CERN-OHL-P v2
--------------------------------------------------------------------------------
| Copyright AUDIY 2026 - 2027.                                                 |
|                                                                              |
| This source describes Open Hardware and is licensed under the CERN-OHL-P v2. |
|                                                                              |
| You may redistribute and modify this source and make products using it under |
| the terms of the CERN-OHL-P v2 (https://cern.ch/cern-ohl).                   |
|                                                                              |
| This source is distributed WITHOUT ANY EXPRESS OR IMPLIED WARRANTY,          |
| INCLUDING OF MERCHANTABILITY, SATISFACTORY QUALITY AND FITNESS FOR A         |
| PARTICULAR PURPOSE. Please see the CERN-OHL-P v2 for applicable conditions.  |
--------------------------------------------------------------------------------
*
-----------------------------------------------------------------------------*/
`default_nettype none

module fireeee_clip_det #(
    parameter IN_DATA_WIDTH       = 32,
    parameter COEF_WIDTH          = 32,
    parameter COEF_ROM_ADDR_WIDTH = 6 ,
    parameter OUT_DATA_WIDTH      = 32,
    parameter CLIP_DET_EN         = 1'b1
) (
    input  wire                                                           clk_i,
    input  wire                                                           data_valid_i,
    input  wire signed [IN_DATA_WIDTH+COEF_WIDTH+COEF_ROM_ADDR_WIDTH-1:0] accum_i,
    input  wire                                                           nreset_i,
    output wire                                                           data_valid_o,
    output wire signed [OUT_DATA_WIDTH-1:0]                               data_o,
    output wire                                                           clip_det_o
);

    /**************************************************************************
        Local parameters
    **************************************************************************/
    localparam lp_clip_data_width = IN_DATA_WIDTH + COEF_WIDTH;

    /**************************************************************************
        Internal wire/reg
    **************************************************************************/
    reg  valid_in_reg = 1'b0;
    wire w_valid_posedge_det;

    reg signed [lp_clip_data_width-1:0] accum_in_reg = {(lp_clip_data_width){1'b0}};

    reg                             data_valid_reg = 1'b0;
    reg signed [OUT_DATA_WIDTH-1:0] clip_data      = {(OUT_DATA_WIDTH){1'b0}};
    reg                             clip_det_reg   = 1'b0;

    /**************************************************************************
        Design
    **************************************************************************/
    // Valid positive edge detection
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_in_reg <= 1'b0;
        end else begin
            valid_in_reg <= data_valid_i;
        end
    end

    assign w_valid_posedge_det = ~valid_in_reg & data_valid_i;

    // Input registers
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            accum_in_reg <= {(lp_clip_data_width){1'b0}};
        end else begin
            if (w_valid_posedge_det) begin
                accum_in_reg <= accum_i[lp_clip_data_width-1:0];
            end else begin
                accum_in_reg <= accum_in_reg;
            end
        end
    end

    generate
        if (CLIP_DET_EN) begin: genblk_CLIP_DET_ENABLE
            // Full-scaling Output & Clip detection enable
            always @(posedge clk_i) begin
                if (!nreset_i) begin
                    data_valid_reg <= 1'b0;
                    clip_data      <= {(OUT_DATA_WIDTH){1'b0}};
                    clip_det_reg   <= 1'b0;
                end else begin
                    if (w_valid_posedge_det) begin
                        data_valid_reg <= 1'b1;

                        case (accum_in_reg[lp_clip_data_width-1:lp_clip_data_width-2])
                            2'b00: begin
                                // +6dB Pass-through
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end

                            2'b01: begin
                                // Clip to Max
                                clip_data    <= {1'b0, {(OUT_DATA_WIDTH-1){1'b1}}};
                                clip_det_reg <= 1'b1;
                            end

                            2'b10: begin
                                // Clip to Min
                                clip_data    <= {1'b1, {(OUT_DATA_WIDTH-1){1'b0}}};
                                clip_det_reg <= 1'b1;
                            end

                            2'b11: begin
                                // +6dB Pass-through
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end

                            default: begin
                                // +6dB Pass-through
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end 
                        endcase
                    end else begin
                        // hold
                        data_valid_reg <= 1'b0;
                        clip_data      <= clip_data;
                        clip_det_reg   <= clip_det_reg;
                    end     
                end
            end
        end else begin: genblk_CLIP_DET_DISABLE
            // Full-scaling Output & Clip detection disable
            always @(posedge clk_i) begin
                if (!nreset_i) begin
                    data_valid_reg <= 1'b0;
                    clip_data      <= {(OUT_DATA_WIDTH){1'b0}};
                    clip_det_reg   <= 1'b0;
                end else begin
                    clip_det_reg <= 1'b0;

                    if (w_valid_posedge_det) begin
                        // Pass-through
                        data_valid_reg <= 1'b1;
                        clip_data      <= accum_in_reg[lp_clip_data_width-1:lp_clip_data_width-OUT_DATA_WIDTH];
                    end else begin
                        // hold
                        data_valid_reg <= 1'b0;
                        clip_data      <= clip_data;
                    end     
                end
            end
        end
    endgenerate

    // Output assign
    assign data_valid_o = data_valid_reg;
    assign data_o       = clip_data;
    assign clip_det_o   = clip_det_reg;

    /**************************************************************************
        Formal property checking (w/ SymbiYosys)
    **************************************************************************/
    `ifdef FORMAL
        reg formal_en = 1'b0;
        reg [COEF_ROM_ADDR_WIDTH-1:0] valid_count = {(COEF_ROM_ADDR_WIDTH){1'b0}};

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                formal_en <= 1'b0;
            end else begin
                if (w_valid_posedge_det) begin
                    formal_en <= 1'b1;
                end else begin
                    formal_en <= formal_en;
                end
            end
        end

        always @(posedge clk_i) begin
            valid_count <= valid_count + 1'b1;
        end

        always @(posedge clk_i) begin
            assume_valid_i: assume (
                data_valid_i == &valid_count
            );
        end

        always @(posedge clk_i) begin
            if (nreset_i && formal_en) begin
                // Property 01: Toggle data_valid_o one cycle after data_valid_i
                //              transitions from 1'b0 to 1'b1.
                if ($past(data_valid_i, 1)) begin
                    f_valid_latency: assert (
                        data_valid_o
                    );
                end

                // Property 02: data_valid_o remains asserted for one cycle.
                if ($fell(data_valid_o)) begin
                    f_valid_out_1cycle: assert (
                        ~$past(data_valid_o, 2) & $past(data_valid_o, 1)
                    );
                end

                // Property 03: The output data data_o changes at the same time
                //              as data_valid_o is asserted.
                if ($changed(data_o)) begin
                    f_data_out_change_timing: assert (
                        $rose(data_valid_o)
                    );
                end

                // Property 04: While data_valid_o is 1'b0, the output data data_o
                //              is held constant.
                if (!data_valid_o) begin
                    f_data_out_keep: assert (
                        $stable(data_o)
                    );
                end
            end
        end
    `endif // FORMAL
    
endmodule

`default_nettype wire
