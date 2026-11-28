module isp_conv_matrix #(
  parameter PIXEL_WIDTH      = -1,
  parameter CORE_CONV_HEIGHT = -1,
  parameter CORE_CONV_WIDTH  = -1,
  parameter CONV_VALUE_WIDTH = -1
)
(
  input  logic                         clk_i  ,
  input  logic                         init_i ,
  input  logic                         valid_i,
  input  logic [PIXEL_WIDTH      -1:0] pixel_i [CORE_CONV_HEIGHT -1:0][CORE_CONV_WIDTH -1:0],

  output logic                         valid_o,
  output logic [CONV_VALUE_WIDTH -1:0] conv_o
);

localparam NODE_NUM   = CORE_CONV_HEIGHT*CORE_CONV_WIDTH;
localparam MULT_WIDTH = 2*PIXEL_WIDTH;

logic [MULT_WIDTH -1:0] node_mult [CORE_CONV_HEIGHT -1:0][CORE_CONV_WIDTH -1:0];
logic [MULT_WIDTH -1:0] sum_rows  [CORE_CONV_HEIGHT -1:0];

generate
  for (genvar height_idx = 0; height_idx < CORE_CONV_HEIGHT; ++height_idx) begin
    for (genvar width_idx = 0; width_idx < CORE_CONV_WIDTH; ++width_idx) begin
      isp_node #(
        .PIXEL_WIDTH(PIXEL_WIDTH)
      ) i_node (
        .clk_i   (clk_i                                   ),
        .init_i  (init_i                                  ),
        .valid_i (valid_i                                 ),
        .pixel_i (pixel_i          [height_idx][width_idx]),
        .weight_i(conv_core_weights[height_idx][width_idx]),

        .valid_o (valid_o                                 ),
        .mult_o  (node_mult        [height_idx][width_idx])
      )
    end
  end
endgenerate

generate
  for (genvar height_idx = 0; height_idx < CONV_CORE_HEIGHT; ++height_idx) begin
    always_comb begin
      sum_rows[height_idx] = '0;
      for (int unsigned width_idx = 0; width_idx < CONV_CORE_WIDTH; ++width_idx) begin
        sum_rows[height_idx] += node_mult[height_idx][width_idx];
      end
    end
  end
endgenerate

always_comb begin
  conv_o = '0;
  for (int unsigned height_idx = 0; height_idx < CONV_CORE_HEIGHT; ++height_idx) begin
    conv_o += sum_rows[height_idx];
  end
end

endmodule: isp_conv_matrix