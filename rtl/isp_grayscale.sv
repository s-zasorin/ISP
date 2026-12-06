module isp_grayscale #(
  parameter PIXEL_WIDTH = 8
) (
  input logic  [PIXEL_WIDTH -1:0] red_i  ,
  input logic  [PIXEL_WIDTH -1:0] green_i,
  input logic  [PIXEL_WIDTH -1:0] blue_i ,

  output logic [7:0] gray_o
);

logic [PIXEL_WIDTH -1:0] red_grayscale  ;
logic [PIXEL_WIDTH -1:0] green_grayscale;
logic [PIXEL_WIDTH -1:0] blue_grayscale ;

assign red_grayscale   = (red_i   >> PIXEL_WIDTH'(2)) + (red_i   >> PIXEL_WIDTH'(5));
assign green_grayscale = (green_i >> PIXEL_WIDTH'(1)) + (green_i >> PIXEL_WIDTH'(4));
assign blue_grayscale  = (blue_i  >> PIXEL_WIDTH'(8));

assign gray_o = red_grayscale + green_grayscale + blue_grayscale;

endmodule: isp_grayscale