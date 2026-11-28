module isp_shift_reg #(
  parameter REG_WIDTH = -1
)
(
  input  logic                  clk_i    ,
  input  logic                  aresetn_i,
  input  logic                  shift_en_i,
  output logic [REG_WIDTH -1:0] reg_o
);

logic [REG_WIDTH -1:0] shift_reg_ff;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    shift_reg_ff <= REG_WIDTH'(0);
  else if (~|shift_reg_ff && shift_en_i)
    shift_reg_ff <= REG_WIDTH'(1);
  else if (shift_en_i)
    shift_reg_ff <= {shift_reg_ff[REG_WIDTH -2:0], shift_reg_ff[REG_WIDTH-1]};

assign reg_o = shift_reg_ff;

endmodule: isp_shift_reg