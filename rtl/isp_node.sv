module isp_node #(
  parameter  PIXEL_WIDTH  = -1,
  parameter  WEIGHT_WIDTH = -1,
  localparam MULT_WIDTH   = 2 * PIXEL_WIDTH
)
(
  input  logic                            clk_i    ,
  input  logic                            init_i   ,
  input  logic        [PIXEL_WIDTH  -1:0] pixel_i  ,
  input  logic signed [WEIGHT_WIDTH -1:0] weight_i ,

  output logic        [MULT_WIDTH   -1:0] mult_o
);

logic signed [WEIGHT_WIDTH -1:0] weight_ff;

always_ff @(posedge clk_i)
  if (init_i)
    weight_ff <= weight_i;

assign mult_o  = $signed(weight_ff) * $signed(pixel_i);

endmodule: isp_node