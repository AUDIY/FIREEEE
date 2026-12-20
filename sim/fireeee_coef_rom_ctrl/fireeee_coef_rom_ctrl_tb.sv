/*-----------------------------------------------------------------------------
* fireeee_coef_rom_ctrl_tb.sv
*
*   Testbench for fireeee_coef_rom_ctrl.v
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/20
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

module fireeee_coef_rom_ctrl_tb ();
    
    timeunit 1ns / 1ps;

    localparam COEF_ROM_ADDR_WIDTH = 6;

    reg clk_i        = 1'b0;
    reg data_valid_i = 1'b0;
    reg nreset_i     = 1'b0;

    wire coef_rom_re_o;
    wire [COEF_ROM_ADDR_WIDTH - 1:0] coef_rom_raddr_o;

    integer reset_period = '0;
    reg areset_n   = 1'b0;
    reg reset_sync = 1'b0;

    reg [COEF_ROM_ADDR_WIDTH - 1:0] r_clk_count = '0;

    // DUT
    fireeee_coef_rom_ctrl #(
        .COEF_ROM_ADDR_WIDTH(COEF_ROM_ADDR_WIDTH)
    ) dut (
        .clk_i           (clk_i           ),
        .data_valid_i    (data_valid_i    ),
        .nreset_i        (nreset_i        ),
        .coef_rom_re_o   (coef_rom_re_o   ),
        .coef_rom_raddr_o(coef_rom_raddr_o)
    );

    // VCD generation & finish
    initial begin
        $dumpfile("fireeee_coef_rom_ctrl.vcd");
        $dumpvars(0, fireeee_coef_rom_ctrl_tb);

        #(2 * 4 * (2 ** COEF_ROM_ADDR_WIDTH) + 1) $finish();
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

        reset_period = $urandom_range(4 * (2 ** COEF_ROM_ADDR_WIDTH), 5 * (2 ** COEF_ROM_ADDR_WIDTH));
        #(reset_period) areset_n = 1'b0;

        #4 areset_n = 1'b1;
    end

    always @(posedge clk_i) begin
        reset_sync <= areset_n;
        nreset_i   <= reset_sync;
    end

    always @(posedge clk_i) begin
        r_clk_count <= r_clk_count + 1'b1;
    end

    // Data valid generation
    always @(posedge clk_i) begin
        if (&r_clk_count) begin
            data_valid_i <= 1'b1;
        end else begin
            data_valid_i <= 1'b0;
        end
    end

    // SystemVerilog assertion (for supported simulator software)
    `ifdef SVA
        reg r_sva_en = 1'b0;

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                r_sva_en <= 1'b0;
            end else begin
                r_sva_en <= nreset_i;
            end
        end

        // Property 01: After reset, coef_rom_re_o is asserted one clock cycle
        //              after the input data valid flag (data_valid_i) toggles.
        property re_after_valid_in;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(coef_rom_re_o) |-> ($past(data_valid_i, 1) && !$past(data_valid_i, 2));
        endproperty

        // Property 02: the read enable (coef_rom_re_o) remains high at
        //              all times except during reset.
        property re_stable_valid_in_zero;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            !data_valid_i |=> $stable(coef_rom_re_o);
        endproperty

        // Property 03: When the input data valid flag (data_valid_i) is asserted,
        //              the read address (coef_rom_raddr_o) points to the starting address.
        property raddr_zero_after_valid_in;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(data_valid_i) |=> (coef_rom_raddr_o == {(COEF_ROM_ADDR_WIDTH){1'b0}});
        endproperty

        // Property 04: The read address (coef_rom_raddr_o) increments by one
        //              on each subsequent clock cycle.
        property raddr_increment_when_valid_in_zero;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            (coef_rom_re_o & !$fell(data_valid_i)) |-> 
            (coef_rom_raddr_o == ($past(coef_rom_raddr_o, 1) + 1'b1))
        endproperty

        a_re_after_valid_in                 : assert property (re_after_valid_in                 );
        a_re_stable_valid_in_zero           : assert property (re_stable_valid_in_zero           );
        a_raddr_zero_after_valid_in         : assert property (raddr_zero_after_valid_in         );
        a_raddr_increment_when_valid_in_zero: assert property (raddr_increment_when_valid_in_zero);
        
        `ifdef FUNCTIONAL_COVERAGE
            c_re_after_valid_in                 : cover property (re_after_valid_in                 );
            c_re_stable_valid_in_zero           : cover property (re_stable_valid_in_zero           );
            c_raddr_zero_after_valid_in         : cover property (raddr_zero_after_valid_in         );
            c_raddr_increment_when_valid_in_zero: cover property (raddr_increment_when_valid_in_zero);
        `endif // FUNCTIONAL_COVERAGE
    `endif // SVA

endmodule

`default_nettype wire
