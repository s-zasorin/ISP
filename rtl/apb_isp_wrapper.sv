module apb_isp_wrapper #(
  parameter APB_ADDR_WIDTH  = -1,
  parameter APB_DATA_WIDTH  = -1,
  parameter PIXEL_WIDTH     = -1,
  parameter LINE_BUFFER_NUM = -1,
  parameter IMAGE_WIDTH     = -1,
  parameter TRESHOLD_WIDTH  = -1,
  parameter WEIGHT_WIDTH    = -1,
  parameter CONV_SIZE       = -1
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

// CSR wrapper
logic                       work_enable;
logic [PIXEL_WIDTH    -1:0] red;
logic [PIXEL_WIDTH    -1:0] green;
logic [PIXEL_WIDTH    -1:0] blue;
logic [TRESHOLD_WIDTH -1:0] treshold;
logic                       hs;
logic                       vs;
logic                       rgb_valid;
logic [PIXEL_WIDTH    -1:0] weights [CONV_SIZE -1:0][CONV_SIZE -1:0];
logic                       output_level;
logic                       output_level_valid;

// ISP interface
logic [RGB_WIDTH -1:0] s_tdata;
logic                  s_tvalid;
logic                  s_tready;

logic                  m_tvalid;
logic                  m_tready;
logic                  m_tdata ;

assign s_tdata = {red, green, blue, hs, vs};

isp_csr_wrapper #(
  .APB_ADDR_WIDTH(APB_ADDR_WIDTH),
  .APB_DATA_WIDTH(APB_DATA_WIDTH),
  .PIXEL_WIDTH   (PIXEL_WIDTH   ),
  .WEIGHT_WIDTH  (WEIGHT_WIDTH  )
) i_csr (
  .clk_i              (px_clk_i          ),
  .aresetn_i          (aresetn_i         ),

  .s_ready_i          (s_tready          ),
  .red_o              (red               ),
  .green_o            (green             ),
  .blue_o             (blue              ),
  .work_enable_o      (work_enable       ),
  .treshold_o         (treshold          ),
  .hs_o               (hs                ),
  .vs_o               (vs                ),
  .valid_o            (s_tvalid          ),
  .m_ready_o          (m_tready          ),
  .conv_weights_o     (weights           ),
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
  .PIXEL_WIDTH    (PIXEL_WIDTH    ),
  .LINE_BUFFER_NUM(LINE_BUFFER_NUM),
  .CONV_SIZE      (CONV_SIZE      ),
  .IMAGE_WIDTH    (IMAGE_WIDTH    ),
  .WEIGHT_WIDTH   (WEIGHT_WIDTH   ),
  .TRESHOLD_WIDTH (TRESHOLD_WIDTH )
) i_isp (
  .px_clk_i     (px_clk_i   ),
  .aresetn_i    (aresetn_i  ),

  .s_valid_i    (s_tvalid   ),
  .s_tdata_i    (s_tdata    ),
  .s_tready_o   (s_tready   ),

  .m_valid_o    (m_tvalid   ),
  .m_ready_i    (m_tready   ),
  .m_tdata_o    (m_tdata    ),

  .treshold_i   (treshold   ),
  .weights_i    (weights    ),
  .work_enable_i(work_enable)
);

endmodule: apb_isp_wrapper