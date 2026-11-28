module isp_node #(
  parameter  PIXEL_WIDTH  = -1,
  parameter  WEIGHT_WIDTH = -1,
  localparam MULT_WIDTH   = 2 * PIXEL_WIDTH
)
(
  input  logic                     clk_i   ,
  input  logic                     init_i  ,
  input  logic                     valid_i ,
  input  logic [PIXEL_WIDTH  -1:0] pixel_i ,
  input  logic [WEIGHT_WIDTH -1:0] weight_i,

  output logic                     valid_o ,
  output logic [MULT_WIDTH   -1:0] mult_o
);

logic [WEIGHT_WIDTH -1:0] weight_ff;
logic [MULT_WIDTH   -1:0] mult_ff;
logic                     valid_ff;

always_ff @(posedge clk_i)
  if (init_i)
    weight_ff <= weight_i;

always_ff @(posedge clk_i)
  if (valid_i)
    mult_ff <= weight_ff * pixel_i;

always_ff @(posedge clk or negedge aresetn_i)
  if (~aresetn_i)
    valid_ff <= 1'b0;
  else
    valid_ff <= valid_i;

assign valid_o = valid_ff;
assign mult_o  = mult_ff;

endmodule: isp_node