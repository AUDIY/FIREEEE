/*-----------------------------------------------------------------------------
* fireeee_accum.v
*
*   Multiplied data accumlator
*
* Version: 0.05
* Author : AUDIY
* Date   : 2026/12/30
*
* Port
*   Input
*       clk_i       : Clock
*       data_valid_i: Data valid 
*       mult_i      : Multiplied data
*       nreset_i    : Synchronous reset (Active LOW)
*
*   Output
*       data_valid_o: Data valid for filtered output
*       accum_o     : Accumlated data
*
* Parameter
*       IN_DATA_WIDTH      : Input data bit width
*       COEF_WIDTH         : Coefficient bit width
*       COEF_ROM_ADDR_WIDTH: Coefficient ROM address width
*       IN_REG_DEPTH       : The number of input register
*       OUT_REG_DEPTH      : The number of output register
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

module fireeee_accum #(
    parameter IN_DATA_WIDTH       = 32,
    parameter COEF_WIDTH          = 32,
    parameter COEF_ROM_ADDR_WIDTH = 6 ,
    parameter IN_REG_DEPTH        = 1 ,
    parameter OUT_REG_DEPTH       = 1
) (
    input  wire                                                           clk_i       ,
    input  wire                                                           data_valid_i,
    input  wire signed [IN_DATA_WIDTH+COEF_WIDTH-1:0]                     mult_i      ,
    input  wire                                                           nreset_i    ,
    output wire                                                           data_valid_o,
    output wire signed [IN_DATA_WIDTH+COEF_WIDTH+COEF_ROM_ADDR_WIDTH-1:0] accum_o
);

    /**************************************************************************
        Local parameters
    **************************************************************************/
    localparam lp_in_reg_depth  = (IN_REG_DEPTH < 1)  ? 1 : IN_REG_DEPTH;
    localparam lp_out_reg_depth = (OUT_REG_DEPTH < 1) ? 1 : OUT_REG_DEPTH;

    localparam lp_mult_in_reg_width  = IN_DATA_WIDTH + COEF_WIDTH;
    localparam lp_mult_out_reg_width = lp_mult_in_reg_width + COEF_ROM_ADDR_WIDTH;

    /**************************************************************************
        Internal wire/reg
    **************************************************************************/
    reg signed [lp_mult_out_reg_width-1:0] mult_in_reg [lp_in_reg_depth-1:0];
    reg        [lp_in_reg_depth-1:0]       valid_in_reg = {(lp_in_reg_depth){1'b0}};

    reg  r_data_valid = 1'b0;
    wire w_data_valid_posedge;

    reg  r_data_valid_accum = 1'b0;
    reg  signed [lp_mult_out_reg_width-1:0] add_out_reg = {(lp_mult_out_reg_width){1'b0}};

    reg signed [lp_mult_out_reg_width-1:0] accum_reg = {(lp_mult_out_reg_width){1'b0}};

    reg signed [lp_mult_out_reg_width-1:0] accum_out_reg [0:lp_out_reg_depth-1];
    reg        [lp_out_reg_depth-1:0]      valid_out_reg = {(lp_out_reg_depth){1'b0}};

    integer i, j;

    /**************************************************************************
        Design
    **************************************************************************/
    // Initialize the registers
    initial begin
        // Input registers
        for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
            mult_in_reg[i] = {(lp_mult_out_reg_width){1'b0}};
        end

        // Output registers
        for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
            accum_out_reg[j] = {(lp_mult_out_reg_width){1'b0}};
        end
    end

    // Input registers
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_in_reg <= {(lp_in_reg_depth){1'b0}};

            for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
                mult_in_reg[i] <= {(lp_mult_out_reg_width){1'b0}};
            end
        end else begin
            for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
                if (i == 0) begin
                    valid_in_reg[i] <= data_valid_i;
                    mult_in_reg[i]  <= {{(COEF_ROM_ADDR_WIDTH){mult_i[lp_mult_in_reg_width-1]}}, mult_i};
                end else begin
                    valid_in_reg[i] <= valid_in_reg[i-1];
                    mult_in_reg[i]  <= mult_in_reg[i-1];
                end
            end
        end
    end

    // Valid positive edge detection
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_data_valid <= 1'b0;
        end else begin
            r_data_valid <= valid_in_reg[lp_in_reg_depth-1]; 
        end
    end

    assign w_data_valid_posedge = ~r_data_valid & valid_in_reg[lp_in_reg_depth-1];

    // Accumulator
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_data_valid_accum <= 1'b0;
            add_out_reg        <= {(lp_mult_out_reg_width){1'b0}};
        end else begin
            r_data_valid_accum <= w_data_valid_posedge;

            if (w_data_valid_posedge) begin
                add_out_reg <= mult_in_reg[lp_in_reg_depth-1];
            end else begin
                add_out_reg <= add_out_reg + mult_in_reg[lp_in_reg_depth-1];
            end
        end
    end

    // Fix accumulation result
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            accum_reg <= {(lp_mult_out_reg_width){1'b0}};
        end else begin
            if (w_data_valid_posedge) begin
                accum_reg <= add_out_reg;
            end else begin
                accum_reg <= accum_reg;
            end
        end
    end

    // Output registers
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_out_reg <= {(lp_out_reg_depth){1'b0}};

            for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
                accum_out_reg[j] <= {(lp_mult_out_reg_width){1'b0}};
            end
        end else begin
            for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
                if (j == 0) begin
                    valid_out_reg[j] <= r_data_valid_accum;
                    accum_out_reg[j] <= accum_reg;
                end else begin
                    valid_out_reg[j] <= valid_out_reg[j-1];
                    accum_out_reg[j] <= accum_out_reg[j-1];
                end
            end
        end
    end

    // Output assign
    assign data_valid_o = valid_out_reg[lp_out_reg_depth-1];
    assign accum_o      = accum_out_reg[lp_out_reg_depth-1];

    /**************************************************************************
        Formal property checking (w/ SymbiYosys)
    **************************************************************************/
    `ifdef FORMAL

        localparam total_delay = lp_in_reg_depth + lp_out_reg_depth + 1;

        reg formal_en = 1'b0;
        reg [COEF_ROM_ADDR_WIDTH-1:0] valid_count = {(COEF_ROM_ADDR_WIDTH){1'b0}};

        always @(posedge clk_i) begin
            valid_count <= valid_count + 1'b1;
        end

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                formal_en <= 1'b0;
            end else begin
                if (&valid_count) begin
                    formal_en <= 1'b1;
                end
            end
        end

        always @(posedge clk_i) begin
            assume_valid_cycle: assume (
                data_valid_i == &valid_count
            );

            // Property 01: If nreset_i is asserted, the output data (accum_o) must 
            //              be 0.
            if (!$past(nreset_i)) begin
                f_accum_o_reset: assert (
                    accum_o == {(lp_mult_out_reg_width){1'b0}}
                );
            end

            if (nreset_i && formal_en) begin
                // Property 02: The latency until data_valid_o goes high is calculated
                //              as IN_REG_DEPTH + OUT_REG_DEPTH + 1. IN_REG_DEPTH and 
                //              OUT_REG_DEPTH are each integers greater than or equal to 1.
                if ($rose(data_valid_o)) begin
                    f_valid_latency: assert (
                        $past(data_valid_i, total_delay) && ~$past(data_valid_i, total_delay+1)
                    );
                end

                // Property 03: Each time data_valid_o goes high, it remains high for one clock cycle.
                if ($fell(data_valid_o)) begin
                    f_valid_o_1cycle: assert (
                        $past(data_valid_o, 1) & !$past(data_valid_o, 2)
                    );
                end

                // Property 04: The output data (accum_o) is updated on the same transition
                //              of data_valid_o from 1'b0 to 1'b1.
                if ($changed(accum_o)) begin
                    f_accum_change_with_valid_o: assert (
                        $rose(data_valid_o)
                    );
                end

                // Property 05: The value of accum_o is held when data_valid_o transitions
                //              from 1'b1 to 1'b0 and while data_valid_o is 1'b0.
                if (!data_valid_o) begin
                    f_accum_o_stable: assert(
                        $stable(accum_o)
                    );
                end
            end
        end

    `endif // FORMAL
    
endmodule

`default_nettype wire
