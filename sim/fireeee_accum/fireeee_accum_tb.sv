/*-----------------------------------------------------------------------------
* fireeee_accum_tb.sv
*
*   Testbench for fireeee_accum.v
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/27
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

module fireeee_accum_tb ();

    timeunit 1ns / 1ps;

    localparam IN_DATA_WIDTH       = 4;
    localparam COEF_WIDTH          = 4;
    localparam COEF_ROM_ADDR_WIDTH = 6;
    localparam IN_REG_DEPTH        = 2;
    localparam OUT_REG_DEPTH       = 2;

    localparam lp_in_reg_depth  = (IN_REG_DEPTH < 1)  ? 1 : IN_REG_DEPTH;
    localparam lp_out_reg_depth = (OUT_REG_DEPTH < 1) ? 1 : OUT_REG_DEPTH;

    localparam lp_mult_in_reg_width  = IN_DATA_WIDTH + COEF_WIDTH;
    localparam lp_mult_out_reg_width = lp_mult_in_reg_width + COEF_ROM_ADDR_WIDTH;

    localparam sim_time = {(lp_mult_out_reg_width + 1){1'b1}};

    reg                                   clk_i        = 1'b0;
    reg                                   data_valid_i = 1'b0;
    reg signed [lp_mult_in_reg_width-1:0] mult_i       = {(lp_mult_in_reg_width){1'b0}};
    reg                                   nreset_i     = 1'b0;

    wire                                    data_valid_o;
    wire signed [lp_mult_out_reg_width-1:0] accum_o;

    reg areset_n   = 1'b0;
    reg reset_sync = 1'b0;

    reg unsigned [COEF_ROM_ADDR_WIDTH-1:0] r_clk_count = {(COEF_ROM_ADDR_WIDTH){1'b0}};

    // DUT
    fireeee_accum #(
        .IN_DATA_WIDTH       (IN_DATA_WIDTH      ),
        .COEF_WIDTH          (COEF_WIDTH         ),
        .COEF_ROM_ADDR_WIDTH (COEF_ROM_ADDR_WIDTH),
        .IN_REG_DEPTH        (IN_REG_DEPTH       ),
        .OUT_REG_DEPTH       (OUT_REG_DEPTH      )
    ) dut (
        .clk_i       (clk_i       ),
        .data_valid_i(data_valid_i),
        .mult_i      (mult_i      ),
        .nreset_i    (nreset_i    ),
        .data_valid_o(data_valid_o),
        .accum_o     (accum_o     )
    );

    // VCD generation & finish
    initial begin
        $dumpfile("fireeee_accum.vcd");
        $dumpvars(0, fireeee_accum_tb);

        #sim_time $finish();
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
        #(sim_time/2) areset_n = 1'b0;
        #4 areset_n = 1'b1;
    end

    always @(posedge clk_i) begin
        reset_sync <= areset_n;
        nreset_i   <= reset_sync;
    end

    always @(posedge clk_i) begin
        r_clk_count <= r_clk_count + 1'b1;
    end

    // For generate simulation finish timing
    always @(posedge clk_i) begin
        if (&r_clk_count) begin
            data_valid_i <= 1'b1;
        end else begin
            data_valid_i <= 1'b0;
        end
    end

    // Data generation
    always @(posedge clk_i) begin
        if (&r_clk_count) begin
            mult_i <= mult_i + 1'b1;
        end else begin
            mult_i <= mult_i;
        end
    end

    /************************************************************************** 
        SystemVerilog assertion (for supported simulator software)
    **************************************************************************/
    `ifdef SVA
        
        localparam total_delay = lp_in_reg_depth + lp_out_reg_depth + 1;

        reg r_sva_en = 1'b0;

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                r_sva_en <= 1'b0;
            end else begin
                if (data_valid_i) begin
                    r_sva_en <= 1'b1;
                end else begin
                    r_sva_en <= r_sva_en;
                end
            end
        end

        // Property 01: If nreset_i is asserted, the output data (accum_o) must 
        //              be 0.
        property accum_o_reset;
            @(posedge clk_i)
            !nreset_i |=> (accum_o == {(lp_mult_out_reg_width){1'b0}});
        endproperty

        // Property 02: The latency until data_valid_o goes high is calculated
        //              as IN_REG_DEPTH + OUT_REG_DEPTH + 1. IN_REG_DEPTH and 
        //              OUT_REG_DEPTH are each integers greater than or equal to 1.
        property valid_latency;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            data_valid_i |-> ##(total_delay) data_valid_o;
        endproperty

        // Property 03: Each time data_valid_o goes high, it remains high for one clock cycle.
        property valid_o_1cycle;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(data_valid_o) |=> $fell(data_valid_o);
        endproperty

        // Property 04: The output data (accum_o) is updated on the same transition
        //              of data_valid_o from 1'b0 to 1'b1.
        property accum_change_with_valid_o;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $changed(accum_o) |-> $rose(data_valid_o);
        endproperty

        // Property 05: The value of accum_o is held when data_valid_o transitions
        //              from 1'b1 to 1'b0 and while data_valid_o is 1'b0.
        property accum_o_stable;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            !data_valid_o |-> $stable(accum_o);
        endproperty

        a_accum_o_reset            : assert property (accum_o_reset            );
        a_valid_latency            : assert property (valid_latency            );
        a_valid_o_1cycle           : assert property (valid_o_1cycle           );
        a_accum_change_with_valid_o: assert property (accum_change_with_valid_o);
        a_accum_o_stable           : assert property (accum_o_stable           );

        `ifdef SVA_COVERAGE
            c_accum_o_reset            : cover property (accum_o_reset            );
            c_valid_latency            : cover property (valid_latency            );
            c_valid_o_1cycle           : cover property (valid_o_1cycle           );
            c_accum_change_with_valid_o: cover property (accum_change_with_valid_o);
            c_accum_o_stable           : cover property (accum_o_stable           );
        `endif // SVA_COVERAGE

    `endif // SVA
    
endmodule

`default_nettype wire
