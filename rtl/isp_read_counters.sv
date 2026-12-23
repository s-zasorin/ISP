module isp_read_counters #(
  parameter  PORT_IN   = -1,
  parameter  PORT_OUT  = -1,
  localparam CNT_WIDTH = $clog2(PORT_IN)
)
(
  input  logic                  clk_i    ,
  input  logic                  aresetn_i,
  input  logic                  incr_en_i,
  input  logic                  init_i   ,
  output logic [CNT_WIDTH -1:0] rd_cnt_o [PORT_OUT -1:0]
);

logic [CNT_WIDTH -1:0] rd_cnt_ff [PORT_OUT -1:0];

generate
  for (genvar cnt_idx = 0; cnt_idx < PORT_OUT; ++cnt_idx) begin: g_rd_cnt
    always_ff @(posedge clk_i or negedge aresetn_i)
      if (~aresetn_i)
        rd_cnt_ff[cnt_idx] <= CNT_WIDTH'(0);
      else if (init_i)
        rd_cnt_ff[cnt_idx] <= CNT_WIDTH'(cnt_idx);
      else if (incr_en_i) begin
        if (rd_cnt_ff[cnt_idx] == (PORT_IN - 1))
          rd_cnt_ff[cnt_idx] <= CNT_WIDTH'(0);
        else
          rd_cnt_ff[cnt_idx] <= rd_cnt_ff[cnt_idx] + CNT_WIDTH'(1);
      end
  end: g_rd_cnt
endgenerate

assign rd_cnt_o = rd_cnt_ff;

endmodule: isp_read_counters