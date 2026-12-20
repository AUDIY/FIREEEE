/*-----------------------------------------------------------------------------
* fireeee_data_ram_ctrl.v
*
*   Input data RAM controller
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/19
*
* Port
*   Input
*       clk_i       : Clock
*       data_valid_i: Data valid 
*       nreset_i    : Synchronous reset (Active LOW)
*
*   Output
*       data_ram_we_o   : RAM write enable
*       data_ram_waddr_o: RAM write address
*       data_ram_re_o   : RAM read enable
*       data_ram_raddr_o: RAM read address
*       data_valid_o    : Data valid for filtered output
*
* Parameter
*       DATA_RAM_ADDR_WIDTH: RAM address bit width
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

module fireeee_data_ram_ctrl #(
    parameter DATA_RAM_ADDR_WIDTH = 9
) (
    input  wire                           clk_i,
    input  wire                           data_valid_i,
    input  wire                           nreset_i,
    output wire                           data_ram_we_o,
    output wire [DATA_RAM_ADDR_WIDTH-1:0] data_ram_waddr_o,
    output wire                           data_ram_re_o,
    output wire [DATA_RAM_ADDR_WIDTH-1:0] data_ram_raddr_o,
    output wire                           data_valid_o
);

    /**************************************************************************
        Internal wire/reg
    **************************************************************************/
    reg  r_data_valid = 1'b0;
    wire w_data_valid_posedge;

    reg r_we = 1'b0;

    reg [DATA_RAM_ADDR_WIDTH-1:0] r_waddr    = {(DATA_RAM_ADDR_WIDTH){1'b0}};
    reg [DATA_RAM_ADDR_WIDTH-1:0] r_raddr    = {(DATA_RAM_ADDR_WIDTH){1'b0}};
    reg [DATA_RAM_ADDR_WIDTH-1:0] r_addr_ptr = {(DATA_RAM_ADDR_WIDTH){1'b0}};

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

    // Update address pointer
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_addr_ptr <= {(DATA_RAM_ADDR_WIDTH){1'b0}};
        end else begin
            if (w_data_valid_posedge) begin
                r_addr_ptr <= r_addr_ptr + 1'b1;
            end else begin
                r_addr_ptr <= r_addr_ptr;
            end
        end
    end

    // Update write address & enable
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_we    <= 1'b0;
            r_waddr <= {(DATA_RAM_ADDR_WIDTH){1'b0}};
        end else begin
            if (w_data_valid_posedge) begin
                r_we    <= 1'b1;
                r_waddr <= r_addr_ptr;
            end else begin
                r_we    <= 1'b0;
                r_waddr <= r_waddr;
            end
        end
    end

    // Update read address
    always @(posedge clk_i) begin
        if (!nreset_i) begin
            r_raddr <= {(DATA_RAM_ADDR_WIDTH){1'b0}};
        end else begin
            if (w_data_valid_posedge) begin
                r_raddr <= r_addr_ptr + 1'b1;
            end else begin
                r_raddr <= r_raddr + 1'b1;
            end
        end
    end

    // Output assign
    assign data_ram_we_o    = r_we;
    assign data_ram_waddr_o = r_waddr;
    assign data_ram_re_o    = ~(r_we & (r_waddr == r_raddr));
    assign data_ram_raddr_o = r_raddr;
    assign data_valid_o     = (r_raddr == (r_waddr + 1'b1));

    /**************************************************************************
        Formal property checking (w/ SymbiYosys)
    **************************************************************************/
    `ifdef FORMAL
        reg [DATA_RAM_ADDR_WIDTH-1:0] r_valid_count = {(DATA_RAM_ADDR_WIDTH){1'b0}};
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
                r_valid_count <= {(DATA_RAM_ADDR_WIDTH){1'b0}};
            end else begin
                r_valid_count <= r_valid_count + 1'b1;
            end
        end

        always @(posedge clk_i) begin
            assume_data_valid_period: assume (
                data_valid_i == &r_valid_count
            );

            if (nreset_i && r_formal_en) begin
                // Property 01: The write enable data_ram_we_o is asserted one cycle
                //              after the input data valid flag data_valid_i toggles.
                if ($past(data_valid_i, 1)) begin
                    f_we_after_valid_in: assert (
                        $rose(data_ram_we_o)
                    );
                end

                // Property 02: The write address data_ram_waddr_o is updated at the
                //              same time the write enable data_ram_we_o is asserted.
                if ($changed(data_ram_waddr_o)) begin
                    f_waddr_update_with_we: assert (
                        $rose(data_ram_we_o)
                    );
                end

                // Property 03: data_ram_we_o must have 1 clk_i cycle pulse width.
                if ($fell(data_ram_we_o)) begin
                    f_we_pulse_1cycle: assert (
                        $past(data_ram_we_o, 1) && !$past(data_ram_we_o, 2)
                    );
                end

                // Property 04: The write address data_ram_waddr_o must be stable
                //              when the write enable data_ram_we_o is 1'b0.
                if (!data_ram_we_o) begin
                    f_waddr_keep_when_we_zero: assert (
                        $stable(data_ram_waddr_o)
                    );
                end

                // Property 05: The read enable data_ram_re_o remains asserted
                //              at all times except immediately after reset.
                f_re_always_enable: assert (data_ram_re_o == 1'b1);

                // Property 06: When the input data valid flag data_valid_i is asserted,
                //              the read address data_ram_raddr_o points to the address
                //              immediately following the write address data_ram_waddr_o.
                if ($past(data_valid_i, 1)) begin
                    f_raddr_value_when_valid_in: assert (
                        data_ram_raddr_o == (data_ram_waddr_o + 1'b1)
                    );
                end

                // Property 07: The read address data_ram_raddr_o increments by one
                //              on each clock cycle.
                if (!data_valid_o) begin
                    f_raddr_increment_when_valid_out_zero: assert (
                        (data_ram_raddr_o == ($past(data_ram_raddr_o, 1) + 1'b1)) ||
                        (~|$past(data_ram_raddr_o, 1) && ~|data_ram_raddr_o)
                    );
                end
                
                // Property 08: The output data valid flag data_valid_o is toggled to
                //              1 when the read address data_ram_raddr_o points to the
                //              address immediately following the write address data_ram_waddr_o.
                if (data_valid_o) begin
                    f_data_valid_out_condition: assert (
                        data_ram_raddr_o == (data_ram_waddr_o + 1'b1)
                    );
                end

                // Property 09: data_valid_o must have 1 clk_i cycle pulse width.
                if ($fell(data_valid_o)) begin
                    f_data_valid_o_pulse_1cycle: assert (
                        $past(data_valid_o, 1) && !$past(data_valid_o, 2)
                    );
                end
            end
        end
    `endif // FORMAL
    
endmodule

`default_nettype wire
