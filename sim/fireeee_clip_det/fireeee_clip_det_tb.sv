`default_nettype none

module fireeee_clip_det_tb ();

    timeunit 1ns / 1ps;

    localparam int unsigned    IN_DATA_WIDTH       = 32;
    localparam int unsigned    COEF_WIDTH          = 32;
    localparam int unsigned    COEF_ROM_ADDR_WIDTH = 2 ;
    localparam int unsigned    OUT_DATA_WIDTH      = 32;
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
    reg unsigned [LP_MULT_WIDTH-1:0]       accum_rand = '0;

    time seed = $time;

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

    initial begin
        $dumpfile("fireeee_clip_det.vcd");
        $dumpvars(0, fireeee_clip_det_tb);

        #1000 $finish();
    end

    initial begin
        forever begin
            #1 clk_i = ~clk_i;
        end
    end

    initial begin
        #1 areset_n = 1'b1;
    end

    always @(posedge clk_i) begin
        areset_reg <= areset_n;
        nreset_i   <= areset_reg;
    end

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

    always @(posedge clk_i) begin
        if (&clk_count) begin
            for (int i = 0; i < LP_MULT_WIDTH; i += 1) begin
                accum_rand[i] = $dist_uniform(seed, 0, 1);
            end
            accum_i <= {{(COEF_ROM_ADDR_WIDTH){accum_rand[LP_MULT_WIDTH-1]}}, accum_rand};
        end else begin
            accum_i <= accum_i;
        end
    end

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

        property valid_latency;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            data_valid_i |=> data_valid_o;
        endproperty

        property valid_out_1cycle;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            $rose(data_valid_o) |=> $fell(data_valid_o);
        endproperty

        property data_out_change_timing;
            @(posedge clk_i) disable iff (!nreset_i || !sva_en)
            $changed(data_o) |-> $rose(data_valid_o);
        endproperty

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

    `ifdef FUNCTIONAL_COVERAGE
        covergroup cg_accum_threshold;
            cp_accum: coverpoint accum_i [LP_IN_WIDTH-1:(LP_IN_WIDTH-(COEF_ROM_ADDR_WIDTH+2))] {
                bins accum_threshold = {
                    {{(COEF_ROM_ADDR_WIDTH){1'b0}}, 2'b00}, // Positive, OK
                    {{(COEF_ROM_ADDR_WIDTH){1'b0}}, 2'b01}, // Positive, Over-flow
                    {{(COEF_ROM_ADDR_WIDTH){1'b1}}, 2'b10}, // Negative, Over-flow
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
