module isp_conv_stage #(
  parameter DATA_WIDTH = -1
)
(
  input  logic                   clk_i        ,
  input  logic                   aresetn_i    ,

  input  logic                   valid_i      ,
  input  logic [DATA_WIDTH -1:0] conv_i       ,

  output logic [DATA_WIDTH -1:0] stage_conv_o ,
  output logic                   stage_valid_o
);

logic [DATA_WIDTH -1:0] conv_ff ;
logic                   valid_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    valid_ff <= 1'b0;
  else
    valid_ff <= valid_i;

always_ff @(posedge clk_i)
  if (valid_i)
    conv_ff <= conv_i;

assign stage_conv_o  = conv_ff ;
assign stage_valid_o = valid_ff;

endmodule: isp_conv_stage