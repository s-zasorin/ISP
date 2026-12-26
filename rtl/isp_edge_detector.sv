module isp_edge_detector (
  input  logic clk_i    ,
  input  logic aresetn_i,
  input  logic event_i  ,

  output logic edge_o
);

logic event_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    event_ff <= 1'b0;
  else
    event_ff <= event_i;

assign edge_o = ~event_ff & event_i;

endmodule: isp_edge_detector