/*-----------------------------------------------------------------------------
* fireeee_clip_det_tb_constraint.sv
*
*   Testbench for fireeee_clip_det.v (w/ constrained random)
*
* Version: 0.05
* Author : AUDIY
* Date   : 2026/12/30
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

/******************************************************************************
    Randomization class
******************************************************************************/
class rand_data #(
    parameter int IN_DATA_WIDTH       = 32,
    parameter int COEF_WIDTH          = 32,
    parameter int COEF_ROM_ADDR_WIDTH = 6
);

    localparam int unsigned accum_width = IN_DATA_WIDTH + COEF_WIDTH + COEF_ROM_ADDR_WIDTH;
    localparam int unsigned rand_width  = IN_DATA_WIDTH + COEF_WIDTH;

    rand bit [accum_width-1:0] a;
    rand bit unsigned [1:0] mode;

    /*************************************************************************
        Constraint 1: random data must include the corner cases
    **************************************************************************/
    constraint c_accum_corner {
        if (mode == 0) {
            a[accum_width-1:rand_width-2] == {(COEF_ROM_ADDR_WIDTH+2){1'b0}};
        } else if (mode == 1) {
            a[accum_width-1:rand_width-2] == {{(COEF_ROM_ADDR_WIDTH){1'b0}}, 2'b01};
        } else if (mode == 2) {
            a[accum_width-1:rand_width-2] == {{(COEF_ROM_ADDR_WIDTH){1'b1}}, 2'b10};
        } else if (mode == 3) {
            a[accum_width-1:rand_width-2] == {(COEF_ROM_ADDR_WIDTH+2){1'b1}};
        }
    }

    constraint mode_dist {
        mode inside {[0:3]};
    }

endclass

module fireeee_clip_det_tb_constraint ();

    timeunit 1ns / 1ps;

    localparam int unsigned    IN_DATA_WIDTH       = 16;
    localparam int unsigned    COEF_WIDTH          = 16;
    localparam int unsigned    COEF_ROM_ADDR_WIDTH = 6 ;
    localparam int unsigned    OUT_DATA_WIDTH      = 16;
    localparam bit             CLIP_DET_EN         = 1'b1;

    localparam int unsigned LP_IN_WIDTH    = IN_DATA_WIDTH + COEF_WIDTH + COEF_ROM_ADDR_WIDTH;
    localparam int unsigned LP_MULT_WIDTH  = IN_DATA_WIDTH + COEF_WIDTH;
    localparam int unsigned LP_RESET_CYCLE = 30000;

    reg                          clk_i        = 1'b0;
    reg                          data_valid_i = 1'b0;
    reg signed [LP_IN_WIDTH-1:0] accum_i      = '0;
    reg                          nreset_i     = 1'b0;

    wire                             data_valid_o;
    wire signed [OUT_DATA_WIDTH-1:0] data_o;
    wire                             clip_det_o;

    reg areset_n   = 1'b0;
    reg areset_reg = 1'b0;

    reg unsigned [COEF_ROM_ADDR_WIDTH-1:0] clk_count  = '0;
    reg signed [LP_IN_WIDTH-1:0]       accum_rand = '0;

    int unsigned reset_period = '0;

    rand_data #(IN_DATA_WIDTH, COEF_WIDTH, COEF_ROM_ADDR_WIDTH) item = new();

    // DUT
    fireeee_clip_det #(
        .IN_DATA_WIDTH      (IN_DATA_WIDTH      ),
        .COEF_WIDTH         (COEF_WIDTH         ),
        .COEF_ROM_ADDR_WIDTH(COEF_ROM_ADDR_WIDTH),
        .OUT_DATA_WIDTH     (OUT_DATA_WIDTH     ),
        .CLIP_DET_EN        (CLIP_DET_EN        )
    ) dut (
        .clk_i       (clk_i       ),
        .data_valid_i(data_valid_i),
        .accum_i     (accum_i     ),
        .nreset_i    (nreset_i    ),
        .data_valid_o(data_valid_o),
        .data_o      (data_o      ),
        .clip_det_o  (clip_det_o  )
    );

    // VCD generation & finish
    initial begin
        $dumpfile("fireeee_clip_det.vcd");
        $dumpvars(0, fireeee_clip_det_tb_constraint);

        #10000 $finish();
    end

    // Clock generation
    initial begin
        forever begin
            #1 clk_i = ~clk_i;
        end
    end

    // Reset generation
    initial begin
        #1 areset_n = 1'b1;

        forever begin
            reset_period = $urandom_range(2500, 5000);
            #(reset_period + 2) areset_n = 1'b0;

            #4 areset_n = 1'b1;
        end
    end

    always @(posedge clk_i) begin
        areset_reg <= areset_n;
        nreset_i   <= areset_reg;
    end

    // Data valid generation
    always @(posedge clk_i) begin
        clk_count <= clk_count + 1'b1;
    end

    always @(posedge clk_i) begin
        if (&clk_count) begin
            data_valid_i <= 1'b1;
        end else begin
            data_valid_i <= 1'b0;
        end
    end

    // Data generation
    always @(posedge clk_i) begin
        if (&clk_count) begin
            if (!item.randomize()) begin
                $fatal(1, "Error: Randomize failed!");

                accum_i <= '0;
            end else begin
                accum_i <= item.a;
            end
        end else begin
            accum_i <= accum_i;
        end
    end

    /************************************************************************** 
        SystemVerilog assertion (for supported simulator software)
    **************************************************************************/
    `ifdef SVA
        reg sva_en = 1'b0;

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                sva_en <= 1'b0;
            end else begin
                if (data_valid_i) begin
                    sva_en <= 1'b1;
                end else begin
                    sva_en <= sva_en;
                end
            end
        end

        // Property 01: Toggle data_valid_o one cycle after data_valid_i
        //              transitions from 1'b0 to 1'b1.
        property valid_latency;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            data_valid_i |=> data_valid_o;
        endproperty

        // Property 02: data_valid_o remains asserted for one cycle.
        property valid_out_1cycle;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            $rose(data_valid_o) |=> $fell(data_valid_o);
        endproperty

        // Property 03: The output data data_o changes at the same time
        //              as data_valid_o is asserted.
        property data_out_change_timing;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            $changed(data_o) |-> $rose(data_valid_o);
        endproperty

        // Property 04: While data_valid_o is 1'b0, the output data data_o
        //              is held constant.
        property data_out_keep;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            !data_valid_o |-> $stable(data_o);
        endproperty

        a_valid_latency         : assert property (valid_latency         );
        a_valid_out_1cycle      : assert property (valid_out_1cycle      );
        a_data_out_change_timing: assert property (data_out_change_timing);
        a_data_out_keep         : assert property (data_out_keep         );

        `ifdef SVA_COVERAGE
            c_valid_latency         : cover property (valid_latency         );
            c_valid_out_1cycle      : cover property (valid_out_1cycle      );
            c_data_out_change_timing: cover property (data_out_change_timing);
            c_data_out_keep         : cover property (data_out_keep         );
        `endif // SVA_COVERAGE
    `endif // SVA

    /**************************************************************************
        Functional coverage (for supported simulator software)
    **************************************************************************/
    `ifdef FUNCTIONAL_COVERAGE
        covergroup cg_accum_threshold;
            cp_accum: coverpoint accum_i [LP_IN_WIDTH-1:(LP_IN_WIDTH-(COEF_ROM_ADDR_WIDTH+2))] {
                bins accum_positive_OK = {
                    {{(COEF_ROM_ADDR_WIDTH){1'b0}}, 2'b00} // Positive, OK
                };

                bins accum_positive_NG = {
                    {{(COEF_ROM_ADDR_WIDTH){1'b0}}, 2'b01} // Positive, Over-flow
                };

                bins accum_negative_NG = {
                    {{(COEF_ROM_ADDR_WIDTH){1'b1}}, 2'b10} // Negative, Over-flow
                };

                bins accum_negative_OK = {
                    {{(COEF_ROM_ADDR_WIDTH){1'b1}}, 2'b11}  // Negative, OK
                };
            }
        endgroup

        cg_accum_threshold cg = new();

        always @(negedge clk_i) begin
            if (nreset_i) begin
                cg.sample(); 
            end
        end
    `endif // FUNCTIONAL_COVERAGE
    
endmodule

`default_nettype wire
