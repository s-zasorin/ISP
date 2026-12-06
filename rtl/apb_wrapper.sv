module apb_wrapper #(
  parameter APB_ADDR_WIDTH = -1,
  parameter APB_DATA_WIDTH = -1,
  parameter 
)
(
  input  logic                       px_clk_i       ,
  input  logic                       aresetn_i      ,
  // APB interface
  input  logic                       s_apb_psel_i   ,
  input  logic                       s_apb_penable_i,
  input  logic                       s_apb_pwrite_i ,
  input  logic [APB_ADDR_WIDTH -1:0] s_apb_paddr_i  ,
  input  logic [APB_DATA_WIDTH -1:0] s_apb_pwdata_i ,
  output logic                       s_apb_pready_o ,
  output logic [APB_DATA_WIDTH -1:0] s_apb_prdata_o ,
  output logic                       s_apb_pslverr_o
);

logic output_level;

isp_csr_wrapper #(
  .APB_ADDR_WIDTH(APB_ADDR_WIDTH),
  .APB_DATA_WIDTH(APB_DATA_WIDTH),
  .PIXEL_WIDTH   (PIXEL_WIDTH   ),
  .WEIGHT_WIDTH  (WEIGHT_WIDTH  )
) i_csr (
  .clk_i              (px_clk_i          ),
  .aresetn_i          (aresetn_i         ),

  .s_ready_i          (rgb_ready         ),
  .red_o              (red               ),
  .green_o            (green             ),
  .blue_o             (blue              ),
  .work_enable_o      (work_enable       ),
  .treshold_o         (treshold          ),
  .hs_o               (hs                ),
  .valid_o            (rgb_valid         ),
  .m_ready_o          (m_ready           ),
  .line_weight_valid_o(valid_weights     ),
  .level_i            (output_level      ),
  .level_vld_i        (output_level_valid),

  .s_apb_psel_i       (s_apb_psel_i      ),
  .s_apb_penable_i    (s_apb_penable_i   ),
  .s_apb_pwrite_i     (s_apb_pwrite_i    ),
  .s_apb_paddr_i      (s_apb_paddr_i     ),
  .s_apb_pwdata_i     (s_apb_pwdata_i    ),
  .s_apb_pready_o     (s_apb_pready_o    ),
  .s_apb_prdata_o     (s_apb_prdata_o    ),
  .s_apb_pslverr_o    (s_apb_pslverr_o   )
);

isp_top #(
  .PIXEL_WIDTH    (),
  .LINE_BUFFER_NUM(),
  .CORE_WIDTH     ()
) i_isp (
  .px_clk_i  (),
  .aresetn_i (),

  .s_valid_i (),
  .s_tdata_i (),
  .s_tready_o(),

  .m_valid_o (),
  .m_ready_i (),
  .m_tdata_o ()
);
endmodule: apb_wrapper