module isp_conv_matrix #(
  parameter  PIXEL_WIDTH      = -1,
  parameter  CONV_SIZE        = -1,
  parameter  WEIGHT_WIDTH     = -1,
  localparam CONV_VALUE_WIDTH = PIXEL_WIDTH << 1
)
(
  input  logic                                clk_i                                               ,
  input  logic                                init_i                                              ,
  input  logic        [PIXEL_WIDTH      -1:0] pixel_i             [CONV_SIZE -1:0][CONV_SIZE -1:0],
  input  logic signed [WEIGHT_WIDTH     -1:0] conv_core_weights_i [CONV_SIZE -1:0][CONV_SIZE -1:0],
  output logic signed [CONV_VALUE_WIDTH -1:0] conv_o
);

localparam NODE_NUM = CONV_SIZE*CONV_SIZE;

logic signed [CONV_VALUE_WIDTH -1:0] node_mult [CONV_SIZE -1:0][CONV_SIZE -1:0];
logic signed [CONV_VALUE_WIDTH -1:0] sum_rows  [CONV_SIZE -1:0];

generate
  for (genvar height_idx = 0; height_idx < CONV_SIZE; ++height_idx) begin
    for (genvar width_idx = 0; width_idx < CONV_SIZE; ++width_idx) begin
      isp_node #(
        .PIXEL_WIDTH (PIXEL_WIDTH ),
        .WEIGHT_WIDTH(WEIGHT_WIDTH)
      ) i_node (
        .clk_i    (clk_i                                     ),
        .init_i   (init_i                                    ),
        .pixel_i  (pixel_i            [height_idx][width_idx]),
        .weight_i (conv_core_weights_i[height_idx][width_idx]),

        .mult_o   (node_mult          [height_idx][width_idx])
      );
    end
  end
endgenerate

generate
  for (genvar height_idx = 0; height_idx < CONV_SIZE; ++height_idx) begin
    always_comb begin
      sum_rows[height_idx] = '0;
      for (int unsigned width_idx = 0; width_idx < CONV_SIZE; ++width_idx) begin
        sum_rows[height_idx] += $signed(node_mult[height_idx][width_idx]);
      end
    end
  end
endgenerate

always_comb begin
  conv_o = '0;
  for (int unsigned height_idx = 0; height_idx < CONV_SIZE; ++height_idx) begin
    conv_o += $signed(sum_rows[height_idx]);
  end
end

endmodule: isp_conv_matrix