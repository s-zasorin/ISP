module isp_treshold #(
  parameter TRESHOLD_WIDTH = -1
  parameter CONV_SUM_WIDTH = -1
)
(
  input logic [TRESHOLD_WIDTH -1:0] treshold_i,
  input logic [CONV_SUM_WIDTH -1:0] value_i   ,

  output logic                      level_o
);

assign level_o = value_i > CONV_SUM_WIDTH'(treshold_i);

endmodule: isp_treshold