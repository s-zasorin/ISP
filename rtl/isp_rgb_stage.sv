module isp_rgb_stage #(
  parameter PIXEL_WIDTH = -1
)
(
  input  logic                    clk_i        ,
  input  logic                    aresetn_i    ,

  input  logic                    valid_i      ,
  input  logic [PIXEL_WIDTH -1:0] red_i        ,
  input  logic [PIXEL_WIDTH -1:0] green_i      ,
  input  logic [PIXEL_WIDTH -1:0] blue_i       ,

  output logic [PIXEL_WIDTH -1:0] stage_red_o  ,
  output logic [PIXEL_WIDTH -1:0] stage_green_o,
  output logic [PIXEL_WIDTH -1:0] stage_blue_o ,
  output logic                    valid_o
);

logic [PIXEL_WIDTH -1:0] red_ff  ;
logic [PIXEL_WIDTH -1:0] green_ff;
logic [PIXEL_WIDTH -1:0] blue_ff ;
logic                    valid_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    valid_ff  <= 1'b0;
  else
    valid_ff <= valid_i;

always_ff @(posedge clk_i)
  if (valid_i)
    red_ff <= red_i;

always_ff @(posedge clk_i)
  if (valid_i)
    green_ff <= green_i;

always_ff @(posedge clk_i)
  if (valid_i)
    blue_ff <= blue_i;

assign stage_red_o   = red_ff  ;
assign stage_green_o = green_ff;
assign stage_blue_o  = blue_ff ;
assign valid_o       = valid_ff;

endmodule: isp_rgb_stage