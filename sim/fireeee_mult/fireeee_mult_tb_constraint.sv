/*-----------------------------------------------------------------------------
* fireeee_mult_tb_constraint.sv
*
*   Testbench for fireeee_mult.v (w/ constrained random)
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/22
*
* License under CERN-OHL-P v2
--------------------------------------------------------------------------------
| Copyright AUDIY 2026.                                                        |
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
class rand_data_coef #(
    parameter int IN_DATA_WIDTH = 32,
    parameter int COEF_WIDTH    = 32
);

    rand bit signed [IN_DATA_WIDTH-1:0] a;
    rand bit signed [COEF_WIDTH-1:0]    b;

    rand bit unsigned [2:0] mode;

    /*************************************************************************
        Constraint 1: random data must include the corner cases
    **************************************************************************/
    constraint c_include_corner {
        mode inside {[0:4]};

        if (mode == 0) {
            a == {1'b1, {(IN_DATA_WIDTH-1){1'b0}}}; // Min
            b == {1'b1, {(COEF_WIDTH-1){1'b0}}};    // Min
        } else if (mode == 1) {
            a == {1'b1, {(IN_DATA_WIDTH-1){1'b0}}}; // Min
            b == {1'b0, {(COEF_WIDTH-1){1'b1}}};    // Max
        } else if (mode == 2) {
            a == {1'b0, {(IN_DATA_WIDTH-1){1'b1}}}; // Max
            b == {1'b1, {(COEF_WIDTH-1){1'b0}}};    // Min
        } else if (mode == 3) {
            a == {1'b0, {(IN_DATA_WIDTH-1){1'b1}}}; // Max
            b == {1'b0, {(COEF_WIDTH-1){1'b1}}};    // Max
        }
    }

    /*************************************************************************
        Constraint 2: random data have 50% appearance ratio
    **************************************************************************/
    constraint mode_dist {
        mode dist {
            0 := 1,
            1 := 1,
            2 := 1,
            3 := 1,
            4 := 4
        };
    }

endclass

module fireeee_mult_tb_constraint ();

    timeunit 1ns / 1ps;

    localparam int unsigned IN_DATA_WIDTH = 4;
    localparam int unsigned COEF_WIDTH    = 4;
    localparam int unsigned IN_REG_DEPTH  = 1;
    localparam int unsigned OUT_REG_DEPTH = 1;

    localparam int unsigned sim_cycle         = 256;
    localparam int unsigned valid_cycle_width = 5  ;

    reg                            clk_i        = 1'b0;
    reg                            data_valid_i = 1'b0;
    reg signed [IN_DATA_WIDTH-1:0] data_i       =   '0;
    reg signed [COEF_WIDTH-1:0]    coef_i       =   '0;
    reg                            nreset_i     = 1'b0;

    wire data_valid_o;
    wire signed [IN_DATA_WIDTH+COEF_WIDTH-1:0] mult_o;

    int unsigned reset_period = '0;

    reg areset_n   = 1'b0;
    reg reset_sync = 1'b0;

    reg [valid_cycle_width-1:0] valid_cycle = '0;

    rand_data_coef #(IN_DATA_WIDTH, COEF_WIDTH) item = new();

    // DUT
    fireeee_mult #(
        .IN_DATA_WIDTH(IN_DATA_WIDTH),
        .COEF_WIDTH   (COEF_WIDTH   ),
        .IN_REG_DEPTH (IN_REG_DEPTH ),
        .OUT_REG_DEPTH(OUT_REG_DEPTH)
    ) dut (
        .clk_i       (clk_i       ),
        .data_valid_i(data_valid_i),
        .data_i      (data_i      ),
        .coef_i      (coef_i      ),
        .nreset_i    (nreset_i    ),
        .data_valid_o(data_valid_o),
        .mult_o      (mult_o      )
    );

    // VCD generation & finish
    initial begin
        $dumpfile("fireeee_mult.vcd");
        $dumpvars(0, fireeee_mult_tb_constraint);

        #sim_cycle $finish();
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
            reset_period = $urandom_range(sim_cycle/4, sim_cycle/2);
            #(reset_period) areset_n = 1'b0;

            #4 areset_n = 1'b1;
        end
    end

    always @(posedge clk_i) begin
        reset_sync <= areset_n;
        nreset_i   <= reset_sync;
    end

    // Data valid generation
    always @(posedge clk_i) begin
        valid_cycle <= valid_cycle + 1'b1;
    end

    always @(posedge clk_i) begin
        if (&valid_cycle) begin
            data_valid_i <= 1'b1;
        end else begin
            data_valid_i <= 1'b0;
        end
    end

    // Data & coefficient generation
    always @(posedge clk_i) begin
        if (!item.randomize()) begin
            $fatal(1, "Error: Randomize failed!");
        end else begin
            //$display("mode: %d, data_i = %d, coef_i = %d", item.mode, item.a, item.b);
        end

        data_i <= item.a;
        coef_i <= item.b;
    end

    /************************************************************************** 
        SystemVerilog assertion (for supported simulator software)
    **************************************************************************/
    `ifdef SVA
        localparam lp_in_reg_depth  = (IN_REG_DEPTH < 1)  ? 1 : IN_REG_DEPTH;
        localparam lp_out_reg_depth = (OUT_REG_DEPTH < 1) ? 1 : OUT_REG_DEPTH;
        localparam total_delay = lp_in_reg_depth + lp_out_reg_depth;

        reg unsigned [total_delay-1:0] sva_en = '0;

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                sva_en <= '0;
            end else begin
                sva_en <= {sva_en[total_delay-2:0], nreset_i};
            end
        end

        // Property 01: The input data (data_i) and FIR filter coefficient (coef_i)
        //              are multiplied, and the result is output on mult_o.
        //              At least one stage of input and output registers is provided
        //              before and after the multiplier, respectively.
        property mult_latency;
            @(negedge clk_i) disable iff (!nreset_i || !sva_en[total_delay-1])
            $past(data_i, total_delay) * $past(coef_i, total_delay) == mult_o;
        endproperty

        // Property 02: The data valid flag (data_valid_i) is delayed by the total
        //              number of input and output register stages and output on data_valid_o.
        property valid_latency;
            @(negedge clk_i) disable iff (!nreset_i || !sva_en[total_delay-1])
            data_valid_i |-> ##(total_delay) data_valid_o;
        endproperty

        a_mult_latency : assert property (mult_latency );
        a_valid_latency: assert property (valid_latency);

        `ifdef SVA_COVERAGE
            c_mult_latency : cover property (mult_latency );
            c_valid_latency: cover property (valid_latency);
        `endif // SVA_COVERAGE
    `endif // SVA

    /**************************************************************************
        Functional coverage (for supported simulator software)
    **************************************************************************/
    `ifdef FUNCTIONAL_COVERAGE
        covergroup cg_data_coef;
            cp_data: coverpoint data_i {
                bins data_min = {{1'b1, {(IN_DATA_WIDTH-1){1'b0}}}};
                bins data_max = {{1'b0, {(IN_DATA_WIDTH-1){1'b1}}}};
            }

            cp_coef: coverpoint coef_i {
                bins coef_min = {{1'b1, {(COEF_WIDTH-1){1'b0}}}};
                bins coef_max = {{1'b0, {(COEF_WIDTH-1){1'b1}}}};
            }

            cp_data_coef: cross cp_data, cp_coef;
        endgroup

        cg_data_coef cg = new();

        always @(negedge clk_i) begin
            if (nreset_i) begin
                cg.sample();
            end
        end
    `endif // FUNCTIONAL_COVERAGE
    
endmodule

`default_nettype wire
