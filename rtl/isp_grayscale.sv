module isp_grayscale #(
  parameter RED_WIDTH        = -1,
  parameter GREEN_WIDTH      = -1,
  parameter BLUE_WIDTH       = -1,
  parameter GRAY_SCALE_WIDTH = -1
)
(
  input logic  [RED_WIDTH        -1:0] red_i,
  input logic  [GREEN_WIDTH      -1:0] green_i,
  input logic  [BLUE_WIDTH       -1:0] blue_i,

  output logic [GRAY_SCALE_WIDTH -1:0] gray_o
);

  logic [RED_WIDTH   -1:0] red_grayscale;
  logic [GREEN_WIDTH -1:0] green_grayscale;
  logic [BLUE_WIDTH  -1:0] blue_grayscale;

  assign red_grayscale   = (red_i   >> RED_WIDTH'(2))   + (red_i   >> RED_WIDTH'(5));
  assign green_grayscale = (green_i >> GREEN_WIDTH'(1)) + (green_i >> GREEN_WIDTH'(4));
  assign blue_grayscale  = (blue_i  >> BLUE_WIDTH'(8));

  assign gray_o = red_grayscale + green_grayscale + blue_grayscale;

endmodule: isp_grayscale