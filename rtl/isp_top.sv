module isp_top #(
  parameter IMAGE_WIDTH      = -1,
  parameter PIXEL_WIDTH      = -1,
  parameter TRESHOLD_WIDTH   = -1,
  parameter LINE_BUFFER_NUM  = -1,
  parameter CONV_CORE_HEIGHT = -1,
  parameter CONV_CORE_WIDTH  = -1,
  parameter WEIGHT_WIDTH     = -1,
  parameter CONV_VALUE_WIDTH = -1
)
(
  // System interface
  input  logic                       px_clk_i       ,
  input  logic                       aresetn_i      ,

  output logic                       px_clk_o       ,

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

logic                        rst_n          ;
logic                        rst            ;

logic                        work_enable    ;

logic                        rgb_handshake  ;
logic                        rgb_ready      ;
logic [PIXEL_WIDTH     -1:0] red            ;
logic [PIXEL_WIDTH     -1:0] green          ;
logic [PIXEL_WIDTH     -1:0] blue           ;
logic [PIXEL_WIDTH     -1:0] treshold       ;

logic                        valid_rgb      ;
logic                        shift_we_en    ;
logic [LINE_BUFFER_NUM -1:0] line_buf_we    ;
logic [PIXEL_WIDTH     -1:0] grayscale      ;
logic [LINE_BUFFER_NUM -1:0] line_buff_valid;
logic                        conv_start     ;
logic                        conv_valid     ;
logic                        state_conv_calc;
logic                        treshold_level ;

CSR_ISP_pkg::CSR_ISP__in_t  isp_hwif_in;
CSR_ISP_pkg::CSR_ISP__out_t isp_hwif_out;

assign rgb_handshake = rgb_valid_i   && rgb_ready;
assign shift_we_en   = rgb_handshake && hs_i;
assign rgb_ready     = state_work;
assign conv_start    = &line_buff_valid;

isp_rgb_stage #(
  .PIXEL_WIDTH(PIXEL_WIDTH)
) i_rgb_stage (
  .clk_i        (clk_i        ),
  .aresetn_i    (aresetn_i    ),

  .valid_i      (rgb_handshake),
  .red_i        (red          ),
  .green_i      (green        ),
  .blue_i       (blue         ),

  .stage_red_o  (red_ff       ),
  .stage_green_o(green_ff     ),
  .stage_blue_o (blue_ff      ),
  .valid_o      (valid_ff     )
);

isp_shift_reg #(
  .REG_WIDTH(LINE_BUFFER_NUM)
) i_we_reg (
  .clk_i     (px_clk_i   ),
  .aresetn_i (aresetn_i  ),
  .shift_en_i(shift_we_en),
  .reg_o     (line_buf_we)
);

isp_grayscale #(
  .PIXEL_WIDTH (PIXEL_WIDTH)
) i_grayscale (
  .red_i  (red_ff   ),
  .green_i(green_ff ),
  .blue_i (blue_ff  ),
  .gray_o (grayscale)
);

generate
  for (genvar line_idx = 0; line_idx < LINE_BUFFER_NUM; ++line_idx) begin
    isp_line_buffer #(
      .BUFFER_DEPTH   (IMAGE_WIDTH    ),
      .DATA_WIDTH     (GRAYSCALE_WIDTH),
      .CONV_CORE_WIDTH(CONV_CORE_WIDTH)
    ) i_line_buffer (
      .clk_i    (px_clk_i                 ),
      .aresetn_i(aresetn_i                ),

      .wr_en_i  (line_buf_we    [line_idx]),
      .wr_data_i(grayscale                ),
      .rd_en_i  (),
      .rd_data_o(),
      .valid_o  (line_buff_valid[line_idx]),
      .ready_o  ()
    );
  end
endgenerate

isp_conv_matrix #(
  .PIXEL_WIDTH     (GRAYSCALE_WIDTH ),
  .CORE_CONV_HEIGHT(CONV_CORE_HEIGHT),
  .CORE_CONV_WIDTH (CONV_CORE_WIDTH )
) i_conv_matrix (
  .clk_i  (clk_i      ),
  .init_i (state_init ),
  .valid_i(),
  .pixel_i(),
  .valid_o(),
  .conv_o ()
);

isp_treshold #(
  .TRESHOLD_WIDTH(TRESHOLD_WIDTH  ),
  .CONV_SUM_WIDTH(CONV_VALUE_WIDTH)
) i_treshold (
  .treshold_i(treshold_i),
  .value_i   (),

  .level_o   (treshold_level)
);

isp_fsm i_fsm
(
  .clk_i            (clk_i    ),
  .aresetn_i        (aresetn_i),
  .state_init_o     (state_init     ),
  .state_conv_calc_o(state_conv_calc)
);

assign px_clk_o = px_clk_i;

endmodule: isp_top