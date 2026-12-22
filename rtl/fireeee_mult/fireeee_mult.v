/*-----------------------------------------------------------------------------
* fireeee_mult.v
*
*   Data & coefficient multiplier
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/22
*
* Port
*   Input
*       clk_i       : Clock
*       data_valid_i: Data valid 
*       data_i      : Input data from RAM
*       coef_i      : Coefficient from ROM
*       nreset_i    : Synchronous reset (Active LOW)
*
*   Output
*       data_valid_o: Data valid for filtered output
*       mult_o      : Multiplied result
*
* Parameter
*       IN_DATA_WIDTH: Input data bit width
*       COEF_WIDTH   : Coefficient bit width
*       IN_REG_DEPTH : The number of input register
*       OUT_REG_DEPTH: The number of output register
*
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

module fireeee_mult #(
    parameter IN_DATA_WIDTH = 32,
    parameter COEF_WIDTH    = 32,
    parameter IN_REG_DEPTH  = 1 ,
    parameter OUT_REG_DEPTH = 1
) (
    input  wire                                       clk_i       ,
    input  wire                                       data_valid_i,
    input  wire signed [IN_DATA_WIDTH-1:0]            data_i      ,
    input  wire signed [COEF_WIDTH-1:0]               coef_i      ,
    input  wire                                       nreset_i    ,
    output wire                                       data_valid_o,
    output wire signed [IN_DATA_WIDTH+COEF_WIDTH-1:0] mult_o
);
    /**************************************************************************
        Local parameters
    **************************************************************************/
    localparam lp_in_reg_depth  = (IN_REG_DEPTH < 1)  ? 1 : IN_REG_DEPTH;
    localparam lp_out_reg_depth = (OUT_REG_DEPTH < 1) ? 1 : OUT_REG_DEPTH;

    /**************************************************************************
        Internal wire/reg
    **************************************************************************/
    reg signed [IN_DATA_WIDTH-1:0]   data_in_reg [lp_in_reg_depth-1:0];
    reg signed [COEF_WIDTH-1:0]      coef_in_reg [lp_in_reg_depth-1:0];
    reg        [lp_in_reg_depth-1:0] valid_in_reg = {(lp_in_reg_depth){1'b0}};

    wire signed [IN_DATA_WIDTH+COEF_WIDTH-1:0] mult;

    reg signed [IN_DATA_WIDTH+COEF_WIDTH-1:0] data_out_reg [lp_out_reg_depth-1:0];
    reg        [lp_out_reg_depth-1:0]         valid_out_reg = {(lp_out_reg_depth){1'b0}};

    integer i;
    integer j;

    /**************************************************************************
        Design
    **************************************************************************/
    // Initialize the registers
    initial begin
        // Input registers
        for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
            data_in_reg[i] = {(IN_DATA_WIDTH){1'b0}};
            coef_in_reg[i] = {(COEF_WIDTH){1'b0}};
        end

        // Output registers
        for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
            data_out_reg[j] = {(IN_DATA_WIDTH + COEF_WIDTH){1'b0}};
        end
    end

    // Input registers
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_in_reg <= {(lp_in_reg_depth){1'b0}};

            for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
                data_in_reg[i] <= {(IN_DATA_WIDTH){1'b0}};
                coef_in_reg[i] <= {(COEF_WIDTH){1'b0}};
            end
        end else begin
            for (i = 0; i < lp_in_reg_depth; i = i + 1) begin
                if (i == 0) begin
                    valid_in_reg[i] <= data_valid_i;
                    data_in_reg[i]  <= data_i;
                    coef_in_reg[i]  <= coef_i;
                end else begin
                    valid_in_reg[i] <= valid_in_reg[i-1];
                    data_in_reg[i]  <= data_in_reg[i-1];
                    coef_in_reg[i]  <= coef_in_reg[i-1];
                end
            end
        end
    end

    // Multiply
    assign mult = data_in_reg[lp_in_reg_depth-1] * coef_in_reg[lp_in_reg_depth-1];

    // Output registers
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_out_reg <= {(lp_out_reg_depth){1'b0}};

            for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
                data_out_reg[j] <= {(IN_DATA_WIDTH + COEF_WIDTH){1'b0}};
            end
        end else begin
            for (j = 0; j < lp_out_reg_depth; j = j + 1) begin
                if (j == 0) begin
                    valid_out_reg[j] <= valid_in_reg[lp_in_reg_depth-1];
                    data_out_reg[j]  <= mult;
                end else begin
                    valid_out_reg[j] <= valid_out_reg[j-1];
                    data_out_reg[j]  <= data_out_reg[j-1];
                end
            end
        end
    end

    // Output assign
    assign data_valid_o = valid_out_reg[lp_out_reg_depth-1];
    assign mult_o       = data_out_reg [lp_out_reg_depth-1];

    /**************************************************************************
        Formal property checking (w/ SymbiYosys)
    **************************************************************************/
    `ifdef FORMAL

        localparam total_delay = lp_in_reg_depth + lp_out_reg_depth;

        reg unsigned [total_delay-1:0] r_formal_en = {(total_delay){1'b0}};

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                formal_en <= '0;
            end else begin
                formal_en <= {formal_en[total_delay-2:0], nreset_i};
            end
        end

        always @(posedge clk_i) begin
            if (nreset_i && r_formal_en[total_delay-1]) begin
                // Property 01: The input data (data_i) and FIR filter coefficient (coef_i)
                //              are multiplied, and the result is output on mult_o.
                //              At least one stage of input and output registers is provided
                //              before and after the multiplier, respectively.
                f_mult_latency: assert (
                    $past(data_i, total_delay) * $past(coef_i, total_delay) == mult_o
                );

                // Property 02: The data valid flag (data_valid_i) is delayed by the total
                //              number of input and output register stages and output on data_valid_o.
                if ($rose(data_valid_o)) begin
                    f_valid_latency: assert (
                        $past(data_valid_i, total_delay) && ~$past(data_valid_i, total_delay+1)
                    );
                end
            end
        end

    `endif // FORMAL
    
endmodule

`default_nettype wire
