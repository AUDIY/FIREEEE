`default_nettype none

module fireeee_clip_det #(
    parameter IN_DATA_WIDTH       = 32,
    parameter COEF_WIDTH          = 32,
    parameter COEF_ROM_ADDR_WIDTH = 6 ,
    parameter OUT_DATA_WIDTH      = 32,
    parameter CLIP_DET_EN         = 1'b1
) (
    input  wire                                                           clk_i,
    input  wire                                                           data_valid_i,
    input  wire signed [IN_DATA_WIDTH+COEF_WIDTH+COEF_ROM_ADDR_WIDTH-1:0] accum_i,
    input  wire                                                           nreset_i,
    output wire                                                           data_valid_o,
    output wire signed [OUT_DATA_WIDTH-1:0]                               data_o,
    output wire                                                           clip_det_o
);

    localparam lp_clip_data_width = IN_DATA_WIDTH + COEF_WIDTH;

    reg  valid_in_reg = 1'b0;
    wire w_valid_posedge_det;

    reg signed [lp_clip_data_width-1:0] accum_in_reg = {(lp_clip_data_width){1'b0}};

    reg                             data_valid_reg = 1'b0;
    reg signed [OUT_DATA_WIDTH-1:0] clip_data      = {(OUT_DATA_WIDTH){1'b0}};
    reg                             clip_det_reg   = 1'b0;

    always @(posedge clk_i) begin
        if (!nreset_i) begin
            valid_in_reg <= 1'b0;
        end else begin
            valid_in_reg <= data_valid_i;
        end
    end

    assign w_valid_posedge_det = ~valid_in_reg & data_valid_i;

    always @(posedge clk_i) begin
        if (!nreset_i) begin
            accum_in_reg <= {(lp_clip_data_width){1'b0}};
        end else begin
            if (w_valid_posedge_det) begin
                accum_in_reg <= accum_i[lp_clip_data_width-1:0];
            end else begin
                accum_in_reg <= accum_in_reg;
            end
        end
    end

    generate
        if (CLIP_DET_EN) begin: genblk_CLIP_DET_ENABLE
            always @(posedge clk_i) begin
                if (!nreset_i) begin
                    data_valid_reg <= 1'b0;
                    clip_data      <= {(OUT_DATA_WIDTH){1'b0}};
                    clip_det_reg   <= 1'b0;
                end else begin
                    if (w_valid_posedge_det) begin
                        data_valid_reg <= 1'b1;

                        case (accum_in_reg[lp_clip_data_width-1:lp_clip_data_width-2])
                            2'b00: begin
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end

                            2'b01: begin
                                clip_data    <= {1'b0, {(OUT_DATA_WIDTH-1){1'b1}}};
                                clip_det_reg <= 1'b1;
                            end

                            2'b10: begin
                                clip_data    <= {1'b1, {(OUT_DATA_WIDTH-1){1'b0}}};
                                clip_det_reg <= 1'b1;
                            end

                            2'b11: begin
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end

                            default: begin
                                clip_data    <= accum_in_reg[lp_clip_data_width-2:lp_clip_data_width-OUT_DATA_WIDTH-1];
                                clip_det_reg <= 1'b0;
                            end 
                        endcase
                    end else begin
                        data_valid_reg <= 1'b0;
                        clip_data      <= clip_data;
                        clip_det_reg   <= clip_det_reg;
                    end     
                end
            end
        end else begin: genblk_CLIP_DET_DISABLE
            always @(posedge clk_i) begin
                if (!nreset_i) begin
                    data_valid_reg <= 1'b0;
                    clip_data      <= {(OUT_DATA_WIDTH){1'b0}};
                    clip_det_reg   <= 1'b0;
                end else begin
                    clip_det_reg <= 1'b0;

                    if (w_valid_posedge_det) begin
                        data_valid_reg <= 1'b1;
                        clip_data      <= accum_in_reg[lp_clip_data_width-1:lp_clip_data_width-OUT_DATA_WIDTH];
                    end else begin
                        data_valid_reg <= 1'b0;
                        clip_data      <= clip_data;
                    end     
                end
            end
        end
    endgenerate

    assign data_valid_o = data_valid_reg;
    assign data_o       = clip_data;
    assign clip_det_o   = clip_det_reg;

    `ifdef FORMAL
        reg formal_en = 1'b0;
        reg [COEF_ROM_ADDR_WIDTH-1:0] valid_count = {(COEF_ROM_ADDR_WIDTH){1'b0}};

        always @(posedge clk_i) begin
            if (!nreset_i) begin
                formal_en <= 1'b0;
            end else begin
                if (w_valid_posedge_det) begin
                    formal_en <= 1'b1;
                end else begin
                    formal_en <= formal_en;
                end
            end
        end

        always @(posedge clk_i) begin
            valid_count <= valid_count + 1'b1;
        end

        always @(posedge clk_i) begin
            assume_valid_i: assume (
                data_valid_i == &Valid_count;
            );
        end

        always @(posedge clk_i) begin
            if (nreset_i && formal_en) begin
                if ($past(data_valid_i, 1)) begin
                    f_valid_latency: assert (
                        data_valid_o
                    );
                end

                if ($fell(data_valid_o)) begin
                    f_valid_out_1cycle: assert (
                        ~$past(data_valid_o, 2) & $past(data_valid_o, 1)
                    );
                end

                if ($changed(data_o)) begin
                    f_data_out_change_timing: assert (
                        $rose(data_valid_o)
                    );
                end

                if (!data_valid_o) begin
                    f_data_out_keep: assert (
                        $stable(data_o)
                    );
                end
            end
        end
    `endif // FORMAL
    
endmodule

`default_nettype wire
