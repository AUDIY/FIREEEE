/*-----------------------------------------------------------------------------
* fireeee_coef_rom_ctrl.v
*
*   Filter coefficient ROM controller
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/20
*
* Port
*   Input
*       clk_i       : Clock
*       data_valid_i: Data valid 
*       nreset_i    : Synchronous reset (Active LOW)
*
*   Output
*       coef_rom_re_o   : ROM read enable
*       coef_rom_raddr_o: ROM read address
*
* Parameter
*       COEF_ROM_ADDR_WIDTH: ROM address bit width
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

module fireeee_coef_rom_ctrl #(
    parameter COEF_ROM_ADDR_WIDTH = 6
) (
    input  wire                           clk_i,
    input  wire                           data_valid_i,
    input  wire                           nreset_i,
    output wire                           coef_rom_re_o,
    output wire [COEF_ROM_ADDR_WIDTH-1:0] coef_rom_raddr_o
);

    /**************************************************************************
        Internal wire/reg
    **************************************************************************/
    reg  r_data_valid = 1'b0;
    wire w_data_valid_posedge;

    reg r_re = 1'b0;
    
    reg [COEF_ROM_ADDR_WIDTH-1:0] r_raddr = {(COEF_ROM_ADDR_WIDTH){1'b0}};

    /**************************************************************************
        Design
    **************************************************************************/
    // Data valid positive edge detection
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_data_valid <= 1'b0;
        end else begin
            r_data_valid <= data_valid_i;
        end
    end

    assign w_data_valid_posedge = ~r_data_valid & data_valid_i;

    // Update read enable
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_re <= 1'b0;
        end else begin
            if (w_data_valid_posedge) begin
                r_re <= 1'b1;
            end else begin
                r_re <= r_re;
            end
        end
    end

    // Update read address
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_raddr <= {(COEF_ROM_ADDR_WIDTH){1'b0}};
        end else begin
            if (w_data_valid_posedge) begin
                r_raddr <= {(COEF_ROM_ADDR_WIDTH){1'b0}};
            end else begin
                r_raddr <= r_raddr + 1'b1;
            end
        end
    end

    // Output assign
    assign coef_rom_re_o    = r_re;
    assign coef_rom_raddr_o = r_raddr;

    /**************************************************************************
        Formal property checking (w/ SymbiYosys)
    **************************************************************************/
    `ifdef FORMAL
        reg [COEF_ROM_ADDR_WIDTH-1:0] r_valid_count = {(COEF_ROM_ADDR_WIDTH){1'b0}};
        reg r_formal_en = 1'b0;

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                r_formal_en <= 1'b0;
            end else begin
                r_formal_en <= 1'b1;
            end
        end

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                r_valid_count <= {(COEF_ROM_ADDR_WIDTH){1'b0}};
            end else begin
                r_valid_count <= r_valid_count + 1'b1;
            end
        end

        always @(posedge clk_i) begin
            assume_data_valid_period: assume (
                data_valid_i == &r_valid_count
            );

            if (nreset_i && r_formal_en) begin
                // Property 01: After reset, coef_rom_re_o is asserted one clock cycle
                //              after the input data valid flag (data_valid_i) toggles.
                if ($rose(coef_rom_re_o)) begin
                    f_re_after_valid_in: assert (
                        $past(data_valid_i, 1) && !$past(data_valid_i, 2)
                    );
                end

                // Property 02: the read enable (coef_rom_re_o) remains high at
                //              all times except during reset.
                if (!$past(data_valid_i)) begin
                    f_re_stable_valid_in_zero: assert (
                        $stable(coef_rom_re_o)
                    );
                end

                // Property 03: When the input data valid flag (data_valid_i) is asserted,
                //              the read address (coef_rom_raddr_o) points to the starting address.
                if (!$past(data_valid_i, 2) && $past(data_valid_i, 1)) begin
                    f_raddr_zero_after_valid_in: assert (
                        coef_rom_raddr_o == {(COEF_ROM_ADDR_WIDTH){1'b0}}
                    );
                end

                // Property 04: The read address (coef_rom_raddr_o) increments by one
                //              on each subsequent clock cycle.
                if (coef_rom_re_o & !$fell(data_valid_i)) begin
                    f_raddr_increment_when_valid_in_zero: assert (
                        (coef_rom_raddr_o == ($past(coef_rom_raddr_o, 1) + 1'b1))
                    );
                end
            end
        end
    `endif // FORMAL

endmodule

`default_nettype wire
