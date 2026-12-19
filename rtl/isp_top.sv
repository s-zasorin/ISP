module isp_top #(
  parameter  CONV_SIZE       = 3            ,
  parameter  LINE_BUFFER_NUM = CONV_SIZE + 1,
  parameter  IMAGE_WIDTH     = 256          ,
  parameter  PIXEL_WIDTH     = 8            ,
  parameter  WEIGHT_WIDTH    = 8            ,
  localparam RGB_WIDTH       = PIXEL_WIDTH * 3
) (
  input  logic                     px_clk_i  ,
  input  logic                     aresetn_i ,

  input  logic [RGB_WIDTH:0]       s_tdata_i ,
  input  logic                     s_tvalid_i,
  output logic                     s_tready_o,

  output logic                     m_tdata_o ,
  output logic                     m_tvalid_o,
  input  logic                     m_tready_i,

  input  logic [PIXEL_WIDTH  -1:0] treshold_i,
  input  logic [WEIGHT_WIDTH -1:0] weights_i [CONV_SIZE -1:0][CONV_SIZE -1:0]
);

  localparam SELECT_WIDTH   = LINE_BUFFER_NUM - CONV_SIZE + 1;
  localparam LINE_IDX_WIDTH = $clog2(LINE_BUFFER_NUM);
  localparam MULT_WIDTH     = PIXEL_WIDTH << 1;

  // Input FIFO signals
  logic [RGB_WIDTH+1:0]         rgb_input_data;
  logic                         rgb_input_valid;
  logic                         rgb_output_ready;
  logic                         hs;
  logic [PIXEL_WIDTH     -1:0]  red;
  logic [PIXEL_WIDTH     -1:0]  green;
  logic [PIXEL_WIDTH     -1:0]  blue;
  logic [PIXEL_WIDTH     -1:0]  grayscale;
  logic                         rgb_input_ready;

  // Line Buffers signals
  logic [LINE_BUFFER_NUM -1:0]  line_buf_we;
  logic [LINE_BUFFER_NUM -1:0]  line_buf_re;
  logic [PIXEL_WIDTH       :0]  line_buf_input_data;
  logic [LINE_BUFFER_NUM -1:0]  line_buf_valid_in;
  logic [LINE_BUFFER_NUM -1:0]  line_buf_valid_out;
  logic [LINE_BUFFER_NUM -1:0]  line_buf_ready_out;
  logic [PIXEL_WIDTH       :0]  line_buf_pixels [LINE_BUFFER_NUM -1:0];
  logic [LINE_BUFFER_NUM -1:0]  line_buf_hs;
  logic [LINE_BUFFER_NUM -1:0]  line_buf_ready_in;
  logic [LINE_IDX_WIDTH  -1:0]  line_buf_recover_idx;
  logic [LINE_BUFFER_NUM -1:0]  line_buff_hs;

  logic [LINE_IDX_WIDTH  -1:0]  read_counters [CONV_SIZE -1:0];

  // Shift register signals
  logic [CONV_SIZE       -1:0]  shift_reg_valid_out;
  logic [CONV_SIZE       -1:0]  shift_ready_up_out;
  // Output FIFO signals
  logic                         output_fifo_ready_in;

  // Convolution Matrix Signals
  logic [PIXEL_WIDTH     -1:0]  pixel_lines [CONV_SIZE -1:0][CONV_SIZE -1:0];
  logic [MULT_WIDTH      -1:0]  conv_value;
  logic                         level;

  // FSM Signals
  logic                         conv_start_state;
  logic                         init_state;
  logic                         fill_state;
  logic                         recover_state;
  logic                         conv_start_en;
  logic                         recover_en;

  // Input RGB FIFO
  isp_fifo #(
    .struct_t(logic[24:0]),
    .DEPTH   (8          )
  ) i_input_fifo (
    .clk_i     (px_clk_i        ),
    .arstn_i   (aresetn_i       ),

    .s_tvalid_i(s_tvalid_i      ),
    .s_tready_o(rgb_input_ready ),
    .s_tdata_i (s_tdata_i       ),

    .m_tvalid_o(rgb_input_valid ),
    .m_tready_i(rgb_output_ready),
    .m_tdata_o (rgb_input_data  )
  );

  assign s_tready_o = rgb_input_ready && ~init_state;
  assign rgb_output_ready = |line_buf_ready_out;

  assign red   = rgb_input_data[24:17];
  assign green = rgb_input_data[16:9];
  assign blue  = rgb_input_data[8:1];
  assign hs    = rgb_input_data[0];

  isp_grayscale i_grayscale (
    .red_i  (red      ),
    .green_i(green    ),
    .blue_i (blue     ),

    .gray_o (grayscale)
  );

  isp_shift_reg_we #(
    .REG_DEPTH(CONV_SIZE)
  ) i_we (
    .clk_i     (px_clk_i   ),
    .aresetn_i (aresetn_i  ),
    .init_i    (init_state ),
    .shift_en_i(hs         ),
    .reg_o     (line_buf_we)
  );

  assign line_buf_input_data = {grayscale, hs};

  isp_recover_reg #(
    .WIDTH(LINE_IDX_WIDTH)
  ) i_recover_reg (
    .clk_i        (px_clk_i            ),
    .aresetn_i    (aresetn_i           ),
    .incr_en_i    (recover_state       ),
    .init_i       (init_state          ),
    .recover_idx_o(line_buf_recover_idx)
  );

  isp_read_counters #(
    .PORT_IN (LINE_BUFFER_NUM),
    .PORT_OUT(CONV_SIZE      )
  ) i_read_counters (
    .clk_i    (px_clk_i     ),
    .aresetn_i(aresetn_i    ),
    .incr_en_i(recover_state),
    .init_i   (init_state   ),

    .rd_cnt_o (read_counters)
  );

  isp_hs_counter #(
    .LIMIT     (CONV_SIZE)
  ) i_hs_counter (
    .clk_i     (px_clk_i     ),
    .aresetn_i (aresetn_i    ),
    .incr_en_i (hs           ),
    .complete_o(conv_start_en)
  );

  assign recover_en = &line_buff_hs;

  isp_fsm i_fsm (
    .clk_i          (px_clk_i        ),
    .aresetn_i      (aresetn_i       ),

    .conv_start_i   (conv_start_en   ),
    .recover_en_i   (recover_en      ),
    .vs_i           (),

    .state_conv_o   (conv_start_state),
    .state_init_o   (init_state      ),
    .state_fill_o   (fill_state      ),
    .state_recover_o(recover_state   )
  );

  generate
    for (genvar line_buf_idx = 0; line_buf_idx < LINE_BUFFER_NUM; ++line_buf_idx) begin
      logic restart_en;
      logic select_dn_ready_in;

      assign line_buf_valid_in[line_buf_idx] = rgb_input_valid & line_buf_we[line_buf_idx];
      assign restart_en                      = recover_state && (line_buf_idx == line_buf_recover_idx);

      always_comb begin
        select_dn_ready_in = 1'b0;
        for (int unsigned conv_idx = 0; conv_idx < CONV_SIZE; ++conv_idx) begin
          if (read_counters[conv_idx] == LINE_IDX_WIDTH'(line_buf_idx)) begin
            select_dn_ready_in = shift_ready_up_out[conv_idx];
          end
        end
      end

      isp_line_buffer #(
        .struct_t(logic[PIXEL_WIDTH:0]),
        .DEPTH   (IMAGE_WIDTH         )
      ) i_line_buf (
        .clk_i     (px_clk_i                        ),
        .arstn_i   (aresetn_i                       ),
        .restart_i (restart_en                      ),

        .s_tvalid_i(line_buf_valid_in [line_buf_idx]),
        .s_tready_o(line_buf_ready_out[line_buf_idx]),
        .s_tdata_i (line_buf_input_data             ),

        .m_tvalid_o(line_buf_valid_out[line_buf_idx]),
        .m_tready_i(select_dn_ready_in              ),
        .m_tdata_o (line_buf_pixels   [line_buf_idx])
      );

      assign line_buff_hs[line_buf_idx] = line_buf_pixels[line_buf_idx][0];
    end
  endgenerate

  // Shift registers
  generate
    for (genvar conv_idx = 0; conv_idx < CONV_SIZE; ++conv_idx) begin
      logic [PIXEL_WIDTH -1:0] select_pixel;
      logic                    select_valid;

      always_comb begin
        select_valid = 1'b0;
        select_pixel = PIXEL_WIDTH'(0);
        for (int unsigned line_buf_idx = 0; line_buf_idx < LINE_BUFFER_NUM; ++line_buf_idx) begin
          if (read_counters[conv_idx] == LINE_IDX_WIDTH'(line_buf_idx)) begin
            select_pixel = line_buf_pixels   [line_buf_idx][PIXEL_WIDTH:1];
            select_valid = line_buf_valid_out[line_buf_idx];
          end
        end
      end

      isp_pixel_shift_reg #(
        .REG_DEPTH  (CONV_SIZE  ),
        .PIXEL_WIDTH(PIXEL_WIDTH)
      ) i_pixel_shift_reg (
        .clk_i       (px_clk_i                     ),
        .aresetn_i   (aresetn_i                    ),

        .pixel_i     (select_pixel                 ),
        .s_tvalid_i  (select_valid                 ),
        .s_tready_o  (shift_ready_up_out [conv_idx]),

        .m_tvalid_o  (shift_reg_valid_out[conv_idx]),
        .m_tready_i  (output_fifo_ready_in         ),
        .pixel_line_o(pixel_lines        [conv_idx])
      );
    end
  endgenerate

  isp_conv_matrix #(
    .PIXEL_WIDTH (PIXEL_WIDTH ),
    .CONV_SIZE   (CONV_SIZE   ),
    .WEIGHT_WIDTH(WEIGHT_WIDTH)
  ) i_conv_matrix (
    .clk_i              (px_clk_i   ),
    .init_i             (init_state ),
    .pixel_i            (pixel_lines),
    .conv_core_weights_i(weights_i  ),
    .conv_o             (conv_value )
  );

  isp_treshold #(
    .PIXEL_WIDTH(PIXEL_WIDTH),
    .CONV_WIDTH (MULT_WIDTH )
  ) isp_treshold (
    .clk_i     (px_clk_i  ),
    .aresetn_i (aresetn_i ),
    .init_i    (init_state),
    .treshold_i(treshold_i),
    .value_i   (conv_value),

    .level_o   (level     )
  );

  isp_fifo #(
    .struct_t(logic),
    .DEPTH   (8    )
  ) i_output_fifo (
    .clk_i     (px_clk_i            ),
    .arstn_i   (aresetn_i           ),

    .s_tvalid_i(&shift_reg_valid_out),
    .s_tready_o(output_fifo_ready_in),
    .s_tdata_i (level               ),

    .m_tvalid_o(m_tvalid_o          ),
    .m_tready_i(m_tready_i          ),
    .m_tdata_o (m_tdata_o           )
  );

endmodule: isp_top