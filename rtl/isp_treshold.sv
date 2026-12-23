module isp_treshold #(
  parameter TRESHOLD_WIDTH = -1,
  parameter CONV_WIDTH     = -1
)
(
  input logic                              clk_i     ,
  input logic                              aresetn_i ,
  input logic                              init_i    ,
  input logic        [TRESHOLD_WIDTH -1:0] treshold_i,
  input logic signed [CONV_WIDTH     -1:0] value_i   ,

  output logic                             level_o
);

logic [TRESHOLD_WIDTH -1:0] treshold_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    treshold_ff <= TRESHOLD_WIDTH'(0);
  else if (init_i)
    treshold_ff <= treshold_i;

assign level_o = $signed(value_i) > $signed(CONV_WIDTH'(treshold_ff));

endmodule: isp_treshold