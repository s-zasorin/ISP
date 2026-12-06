module isp_sign_extend #(
  parameter SRC_WIDTH = -1,
  parameter TGT_WIDTH = -1
)
(
  input  logic [SRC_WIDTH -1:0] src_i,
  output logic [TGT_WIDTH -1:0] tgt_o
);

localparam DELTA_WIDTH = TGT_WIDTH - SRC_WIDTH;

generate
  if (DELTA_WIDTH > 0) begin
    assign tgt_o = {{DELTA_WIDTH{src_i[SRC_WIDTH-1]}, src_i}};
  end
  else begin
    assign tgt_o = src_i;
  end
endgenerate

endmodule: isp_sign_extend