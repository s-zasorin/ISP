module isp_recover_reg #(
  parameter  WIDTH   = -1,
  localparam MAX_NUM = (WIDTH << 1) - 1
)
(
  input  logic              clk_i       ,
  input  logic              aresetn_i   ,
  input  logic              incr_en_i   ,
  input  logic              init_i      ,
  input  logic [WIDTH -1:0] init_value_i,
  output logic [WIDTH -1:0] recover_idx_o
);

  logic [WIDTH -1:0] recover_idx_ff;

  always_ff @(posedge clk_i or negedge aresetn_i) begin
    if (~aresetn_i)
      recover_idx_ff <= WIDTH'(0);
    else if (init_i)
      recover_idx_ff <= init_value_i;
    else if (incr_en_i) begin
      if (recover_idx_ff == MAX_NUM)
        recover_idx_ff <= WIDTH'(0);
      else
        recover_idx_ff <= recover_idx_ff + WIDTH'(1);
    end
  end

  assign recover_idx_o = recover_idx_ff;

endmodule: isp_recover_reg