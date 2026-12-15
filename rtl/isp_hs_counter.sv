module isp_hs_counter #(
  parameter  LIMIT     = -1,
  localparam CNT_WIDTH = $clog2(LIMIT)
)
(
  input  logic clk_i    ,
  input  logic aresetn_i,
  input  logic incr_en_i,

  output logic complete_o
);

logic [CNT_WIDTH -1:0] cnt_ff;

always_ff @(posedge clk_i or negedge aresetn_i) begin
  if (~aresetn_i)
    cnt_ff <= CNT_WIDTH'(0);
  else if (cnt_ff == LIMIT)
    cnt_ff <= cnt_ff - CNT_WIDTH'(1);
  else if (incr_en_i) begin
    cnt_ff <= cnt_ff + CNT_WIDTH'(1);
  end
end

assign complete_o = (cnt_ff == LIMIT);

endmodule: isp_hs_counter