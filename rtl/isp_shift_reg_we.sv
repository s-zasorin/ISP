module isp_shift_reg_we #(
  parameter REG_DEPTH = -1
) (
  input  logic                  clk_i     ,
  input  logic                  aresetn_i ,
  input  logic                  init_i    ,
  input  logic                  shift_en_i,

  output logic [REG_DEPTH -1:0] reg_o
);

logic [REG_DEPTH -1:0] shift_reg_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    shift_reg_ff <= {REG_DEPTH{1'b0}};
  else if (init_i)
    shift_reg_ff <= REG_DEPTH'(1);
  else if (shift_en_i)
    shift_reg_ff <= {shift_reg_ff[REG_DEPTH-2:0], shift_reg_ff[REG_DEPTH-1]};

assign reg_o = shift_reg_ff;

endmodule: isp_shift_reg_we