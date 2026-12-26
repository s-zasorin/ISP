module isp_csr_wrapper #(
  parameter APB_ADDR_WIDTH = -1,
  parameter APB_DATA_WIDTH = -1,
  parameter PIXEL_WIDTH    = -1,
  parameter CONV_SIZE      = -1,
  parameter WEIGHT_WIDTH   = -1,
  parameter TRESHOLD_WIDTH = -1
)
(
  // System interface
  input logic                        clk_i              ,
  input logic                        aresetn_i          ,

  // APB interface
  input  logic                       s_apb_psel_i       ,
  input  logic                       s_apb_penable_i    ,
  input  logic                       s_apb_pwrite_i     ,
  input  logic [APB_ADDR_WIDTH -1:0] s_apb_paddr_i      ,
  input  logic [APB_DATA_WIDTH -1:0] s_apb_pwdata_i     ,
  output logic                       s_apb_pready_o     ,
  output logic [APB_DATA_WIDTH -1:0] s_apb_prdata_o     ,
  output logic                       s_apb_pslverr_o    ,

  input  logic                       s_ready_i          ,
  input  logic                       level_i            ,
  input  logic                       level_vld_i        ,
  output logic [PIXEL_WIDTH    -1:0] red_o              ,
  output logic [PIXEL_WIDTH    -1:0] green_o            ,
  output logic [PIXEL_WIDTH    -1:0] blue_o             ,
  output logic                       work_enable_o      ,
  output logic [TRESHOLD_WIDTH -1:0] treshold_o         ,
  output logic                       rgb_valid_o        ,
  output logic                       m_ready_o          ,
  output logic                       hs_o               ,
  output logic                       vs_o               ,
  output logic [CONV_SIZE      -1:0] line_weight_valid_o,
  output logic [PIXEL_WIDTH    -1:0] conv_weights_o [CONV_SIZE -1:0][CONV_SIZE -1:0]
);

CSR_ISP_pkg::CSR_ISP__in_t  isp_hwif_in;
CSR_ISP_pkg::CSR_ISP__out_t isp_hwif_out;

logic [PIXEL_WIDTH    -1:0] conv_weights_extned [CONV_SIZE -1:0][CONV_SIZE -1:0];
logic [TRESHOLD_WIDTH -1:0] treshold;
logic [TRESHOLD_WIDTH -1:0] shadow_treshold;
logic                       treshold_vld;
logic                       rst_n;

isp_reset_sync i_rst_sync (
  .clk_i    (clk_i    ),
  .aresetn_i(aresetn_i),
  .rstn_o   (rst_n    )
);

assign rst = ~rst_n;

CSR_ISP i_regblock (
  .clk          (clk_i          ),
  .rst          (rst            ),

  .s_apb_psel   (s_apb_psel_i   ),
  .s_apb_penable(s_apb_penable_i),
  .s_apb_pwrite (s_apb_pwrite_i ),
  .s_apb_paddr  (s_apb_paddr_i  ),
  .s_apb_pwdata (s_apb_pwdata_i ),
  .s_apb_pready (s_apb_pready_o ),
  .s_apb_prdata (s_apb_prdata_o ),
  .s_apb_pslverr(s_apb_pslverr_o),

  .hwif_in      (isp_hwif_in    ),
  .hwif_out     (isp_hwif_out   )
);

// HW read, SW write
assign work_enable_o = isp_hwif_out.ISP_CTRL.EN.value;
assign rgb_valid_o   = isp_hwif_out.ISP_CTRL.VLD.value;
assign red_o         = isp_hwif_out.ISP_PIXELS.RED.value;
assign green_o       = isp_hwif_out.ISP_PIXELS.GREEN.value;
assign blue_o        = isp_hwif_out.ISP_PIXELS.BLUE.value;
assign treshold_o    = isp_hwif_out.ISP_TRESHOLD.TRESHOLD.value;

generate
  // Line 0
  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_0_0 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_0.W_0.value),
    .tgt_o(conv_weights_o[0][0]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_0_1 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_0.W_1.value),
    .tgt_o(conv_weights_o[0][1]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_0_2 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_0.W_2.value),
    .tgt_o(conv_weights_o[0][2]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_0_3 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_0.W_3.value),
    .tgt_o(conv_weights_o[0][3]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_0_4 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_0.W_4.value),
    .tgt_o(conv_weights_o[0][4]                    )
  );

  assign line_weight_valid_o[0] = isp_hwif_out.ISP_LINE_WEIGHT_0.LINE_VALID.value;

  // Line 1
  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_1_0 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_1.W_0.value),
    .tgt_o(conv_weights_o[1][0]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_1_1 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_1.W_1.value),
    .tgt_o(conv_weights_o[1][1]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_1_2 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_1.W_2.value),
    .tgt_o(conv_weights_o[1][2]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_1_3 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_1.W_3.value),
    .tgt_o(conv_weights_o[1][3]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_1_4 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_1.W_4.value),
    .tgt_o(conv_weights_o[1][4]                    )
  );

  assign line_weight_valid_o[1] = isp_hwif_out.ISP_LINE_WEIGHT_1.LINE_VALID.value;

  // Line 2
  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_2_0 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_2.W_0.value),
    .tgt_o(conv_weights_o[2][0]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_2_1 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_2.W_1.value),
    .tgt_o(conv_weights_o[2][1]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_2_2 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_2.W_2.value),
    .tgt_o(conv_weights_o[2][2]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_2_3 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_2.W_3.value),
    .tgt_o(conv_weights_o[2][3]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_2_4 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_2.W_4.value),
    .tgt_o(conv_weights_o[2][4]                    )
  );

  assign line_weight_valid_o[2] = isp_hwif_out.ISP_LINE_WEIGHT_2.LINE_VALID.value;

  if (CONV_SIZE == 5) begin: g_5x5_conv
    // Line 3
    isp_sign_extend #(
      .SRC_WIDTH(WEIGHT_WIDTH),
      .TGT_WIDTH(PIXEL_WIDTH )
    ) i_sign_extend_3_0 (
      .src_i(isp_hwif_out.ISP_LINE_WEIGHT_3.W_0.value),
      .tgt_o(conv_weights_o[3][0]                    )
    );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_3_1 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_3.W_1.value),
    .tgt_o(conv_weights_o[3][1]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_3_2 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_3.W_2.value),
    .tgt_o(conv_weights_o[3][2]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_3_3 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_3.W_3.value),
    .tgt_o(conv_weights_o[3][3]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_3_4 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_3.W_4.value),
    .tgt_o(conv_weights_o[3][4]                    )
  );

  assign line_weight_valid_o[3] = isp_hwif_out.ISP_LINE_WEIGHT_3.LINE_VALID.value;

  // Line 4
  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_4_0 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_4.W_0.value),
    .tgt_o(conv_weights_o[4][0]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_4_1 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_4.W_1.value),
    .tgt_o(conv_weights_o[4][1]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_4_2 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_4.W_2.value),
    .tgt_o(conv_weights_o[4][2]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_4_3 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_4.W_3.value),
    .tgt_o(conv_weights_o[4][3]                    )
  );

  isp_sign_extend #(
    .SRC_WIDTH(WEIGHT_WIDTH),
    .TGT_WIDTH(PIXEL_WIDTH )
  ) i_sign_extend_4_4 (
    .src_i(isp_hwif_out.ISP_LINE_WEIGHT_4.W_4.value),
    .tgt_o(conv_weights_o[4][4]                    )
  );

  assign line_weight_valid_o[4] = isp_hwif_out.ISP_LINE_WEIGHT_4.LINE_VALID.value;

  end: g_5x5_conv
endgenerate

assign vs_o      = isp_hwif_out.ISP_CTRL.HS.value;
assign hs_o      = isp_hwif_out.ISP_CTRL.VS.value;
assign m_ready_o = isp_hwif_out.ISP_CTRL.M_READY.value;

// HW write, SW read
assign isp_hwif_in.ISP_CTRL.S_READY.next     = s_ready_i;
assign isp_hwif_in.ISP_RESULT.LEVEL.next     = level_i;
assign isp_hwif_in.ISP_RESULT.LEVEL_VLD.next = level_vld_i;

endmodule: isp_csr_wrapper