/*-----------------------------------------------------------------------------
* fireeee_data_ram_ctrl_tb.sv
*
*   Testbench for fireeee_data_ram_ctrl.v
*
* Version: 0.04
* Author : AUDIY
* Date   : 2026/12/19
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

module fireeee_data_ram_ctrl_tb ();

    timeunit 1ns / 1ps;

    localparam DATA_RAM_ADDR_WIDTH = 5;
    localparam VALID_I_COUNT_WIDTH = 6;

    reg clk_i        = 1'b0;
    reg data_valid_i = 1'b0;
    reg nreset_i     = 1'b0;

    reg areset_n = 1'b0;

    wire                           data_ram_we_o;
    wire [DATA_RAM_ADDR_WIDTH-1:0] data_ram_waddr_o;
    wire                           data_ram_re_o;
    wire [DATA_RAM_ADDR_WIDTH-1:0] data_ram_raddr_o;

    wire data_valid_o;

    reg [VALID_I_COUNT_WIDTH-1:0] r_clk_count   = '0;
    reg [VALID_I_COUNT_WIDTH-1:0] r_valid_count = '0;

    integer reset_period = '0;
    reg     reset_sync   = 1'b0;

    // DUT
    fireeee_data_ram_ctrl #(
        .DATA_RAM_ADDR_WIDTH(DATA_RAM_ADDR_WIDTH)
    ) dut (
        .clk_i           (clk_i           ),
        .data_valid_i    (data_valid_i    ),
        .nreset_i        (nreset_i        ),
        .data_ram_we_o   (data_ram_we_o   ),
        .data_ram_waddr_o(data_ram_waddr_o),
        .data_ram_re_o   (data_ram_re_o   ),
        .data_ram_raddr_o(data_ram_raddr_o),
        .data_valid_o    (data_valid_o    )
    );

    // VCD generation & finish
    initial begin
        $dumpfile("fireeee_data_ram_ctrl.vcd");
        $dumpvars(0, fireeee_data_ram_ctrl_tb);

        #(2 * 2 * 2 * ((2 ** DATA_RAM_ADDR_WIDTH) ** 2)) $finish();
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
        #(2 * 2 * ((2 ** DATA_RAM_ADDR_WIDTH) ** 2)) areset_n = 1'b0;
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

    always @(posedge clk_i) begin
        if (&r_clk_count) begin
            r_valid_count <= r_valid_count + 1'b1;
        end else begin
            r_valid_count <= r_valid_count;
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

        // Property 01: The write enable data_ram_we_o is asserted one cycle
        //              after the input data valid flag data_valid_i toggles.
        property we_after_valid_in;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(data_valid_i) |=> $rose(data_ram_we_o);
        endproperty

        // Property 02: The write address data_ram_waddr_o is updated at the
        //              same time the write enable data_ram_we_o is asserted.
        property waddr_update_with_we;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $changed(data_ram_waddr_o) |-> $rose(data_ram_we_o);
        endproperty
        
        // Property 03: data_ram_we_o must have 1 clk_i cycle pulse width.
        property we_pulse_1cycle;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(data_ram_we_o) |=> $fell(data_ram_we_o);
        endproperty

        // Property 04: The write address data_ram_waddr_o must be stable
        //              when the write enable data_ram_we_o is 1'b0.
        property waddr_keep_when_we_zero;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            ~data_ram_we_o |-> $stable(data_ram_waddr_o);
        endproperty

        // Property 05: The read enable data_ram_re_o remains asserted
        //              at all times except immediately after reset.
        property re_always_enable;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            data_ram_re_o == 1'b1;
        endproperty

        // Property 06: When the input data valid flag data_valid_i is asserted,
        //              the read address data_ram_raddr_o points to the address
        //              immediately following the write address data_ram_waddr_o.
        property raddr_value_when_valid_in;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            data_valid_i |=> (data_ram_raddr_o == (data_ram_waddr_o + 1'b1));
        endproperty

        // Property 07: The read address data_ram_raddr_o increments by one
        //              on each clock cycle.
        property raddr_increment_when_valid_out_zero;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            ~data_valid_o |-> (data_ram_raddr_o == ($past(data_ram_raddr_o, 1) + 1'b1)) ||
            (~|$past(data_ram_raddr_o, 1) && ~|data_ram_raddr_o);
        endproperty

        // Property 08: The output data valid flag data_valid_o is toggled to
        //              1 when the read address data_ram_raddr_o points to the
        //              address immediately following the write address data_ram_waddr_o.
        property data_valid_out_condition;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            data_valid_o |-> (data_ram_raddr_o == (data_ram_waddr_o + 1'b1));
        endproperty

        // Property 09: data_valid_o must have 1 clk_i cycle pulse width.
        property data_valid_o_pulse_1cycle;
            @(posedge clk_i) disable iff (!nreset_i || !r_sva_en)
            $rose(data_valid_o) |=> $fell(data_valid_o);
        endproperty

        a_we_after_valid_in                  : assert property (we_after_valid_in                  );
        a_waddr_update_with_we               : assert property (waddr_update_with_we               );
        a_we_pulse_1cycle                    : assert property (we_pulse_1cycle                    );
        a_waddr_keep_when_we_zero            : assert property (waddr_keep_when_we_zero            );
        a_re_always_enable                   : assert property (re_always_enable                   );
        a_raddr_value_when_valid_in          : assert property (raddr_value_when_valid_in          );
        a_raddr_increment_when_valid_out_zero: assert property (raddr_increment_when_valid_out_zero);
        a_data_valid_out_condition           : assert property (data_valid_out_condition           );
        a_data_valid_o_pulse_1cycle          : assert property (data_valid_o_pulse_1cycle          );

        `ifdef FUNCTIONAL_COVERAGE
            c_we_after_valid_in                  : cover property (we_after_valid_in                  );
            c_waddr_update_with_we               : cover property (waddr_update_with_we               );
            c_we_pulse_1cycle                    : cover property (we_pulse_1cycle                    );
            c_waddr_keep_when_we_zero            : cover property (waddr_keep_when_we_zero            );
            c_re_always_enable                   : cover property (re_always_enable                   );
            c_raddr_value_when_valid_in          : cover property (raddr_value_when_valid_in          );
            c_raddr_increment_when_valid_out_zero: cover property (raddr_increment_when_valid_out_zero);
            c_data_valid_out_condition           : cover property (data_valid_out_condition           );
            c_data_valid_o_pulse_1cycle          : cover property (data_valid_o_pulse_1cycle          );
        `endif // FUNCTIONAL_COVERAGE
    `endif // SVA
    
endmodule

`default_nettype wire
