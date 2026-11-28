module isp_csr_wrapper #(
  parameter APB_ADDR_WIDTH = -1,
  parameter APB_DATA_WIDTH = -1,
  parameter PIXEL_WIDTH    = -1
)
(
  // System interface
  input logic                        clk_i          ,
  input logic                        aresetn_i      ,

  // APB interface
  input  logic                       s_apb_psel_i   ,
  input  logic                       s_apb_penable_i,
  input  logic                       s_apb_pwrite_i ,
  input  logic [APB_ADDR_WIDTH -1:0] s_apb_paddr_i  ,
  input  logic [APB_DATA_WIDTH -1:0] s_apb_pwdata_i ,
  output logic                       s_apb_pready_o ,
  output logic [APB_DATA_WIDTH -1:0] s_apb_prdata_o ,
  output logic                       s_apb_pslverr_o,

  output logic [PIXEL_WIDTH    -1:0] red_o          ,
  output logic [PIXEL_WIDTH    -1:0] green_o        ,
  output logic [PIXEL_WIDTH    -1:0] blue_o         ,
  output logic                       work_enable_o  ,
  output logic [PIXEL_WIDTH    -1:0] treshold_o
);

isp_reset_sync i_rst_sync (
  .clk_i    (px_clk_i ),
  .aresetn_i(aresetn_i),
  .rstn_o   (rst_n    )
);

assign rst = ~rst_n;

CSR_ISP i_regblock (
  .clk          (px_clk_i       ),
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

assign work_enable = isp_hwif_out.ISP_CTRL.EN.value;
assign valid_rgb   = isp_hwif_out.ISP_CTRL_VLD.value;
assign red         = isp_hwif_out.ISP_PIXELS.RED.value;
assign green       = isp_hwif_out.ISP_PIXELS.GREEN.value;
assign blue        = isp_hwif_out.ISP_PIXELS.BLUE.value;
assign treshold    = isp_hwif_out.ISP_PIXELS.TRESHOLD.value;

endmodule: isp_csr_wrapper