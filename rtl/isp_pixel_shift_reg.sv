module isp_pixel_shift_reg #(
  parameter REG_DEPTH   = -1,
  parameter PIXEL_WIDTH = -1
)
(
  input  logic                    clk_i     ,
  input  logic                    aresetn_i ,

  input  logic [PIXEL_WIDTH -1:0] pixel_i   ,
  input  logic                    hs_i      ,
  input  logic                    s_tvalid_i,
  output logic                    s_tready_o,

  output logic                    m_tvalid_o,
  input  logic                    m_tready_i,
  output logic                    hs_o      ,
  output logic [PIXEL_WIDTH -1:0] pixel_line_o [REG_DEPTH -1:0]
);

logic [REG_DEPTH   -1:0] valid_shift_reg;
logic [PIXEL_WIDTH -1:0] pixel_shift_reg [REG_DEPTH -1:0];
logic [REG_DEPTH   -1:0] hs_shift_reg;
logic                    m_handshake;
logic                    s_handshake;

assign s_handshake = s_tvalid_i && s_tready_o;
assign m_handshake = m_tvalid_o && m_tready_i;

always_ff @(posedge clk_i or negedge aresetn_i)
  if (~aresetn_i)
    valid_shift_reg <= {REG_DEPTH{1'b0}};
  else if (m_handshake)
    valid_shift_reg <= {REG_DEPTH{1'b0}};
  else if (s_handshake)
    valid_shift_reg <= {valid_shift_reg[REG_DEPTH -2:0], 1'b1};

always_ff @(posedge clk_i)
  if (s_handshake)
    pixel_shift_reg <= {pixel_shift_reg[REG_DEPTH -2:0], pixel_i};

always_ff @(posedge clk_i)
  if (s_handshake)
    hs_shift_reg <= {hs_shift_reg[REG_DEPTH -2:0], hs_i};

assign m_tvalid_o = &valid_shift_reg;
assign s_tready_o = ~m_tvalid_o;

generate
  for (genvar depth_idx = 0; depth_idx < REG_DEPTH; ++depth_idx) begin
    assign pixel_line_o[depth_idx] = m_handshake ? pixel_shift_reg[depth_idx] : PIXEL_WIDTH'(0);
  end
endgenerate

  assign hs_o = m_handshake ? hs_shift_reg[REG_DEPTH-1] : 1'b0;

endmodule: isp_pixel_shift_reg