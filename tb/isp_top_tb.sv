module isp_top_tb();

  localparam CONV_SIZE       = 3            ;
  localparam LINE_BUFFER_NUM = CONV_SIZE + 1;
  localparam IMAGE_WIDTH     = 256          ;
  localparam PIXEL_WIDTH     = 8            ;
  localparam WEIGHT_WIDTH    = 8            ;

  logic px_clk_i;
  logic aresetn_i;

  initial begin
    px_clk_i <= 1'b0;
    forever begin
      #5;
      px_clk_i <= ~px_clk_i;
    end
  end

  isp_top #(
    .CONV_SIZE      (CONV_SIZE      ),
    .LINE_BUFFER_NUM(LINE_BUFFER_NUM),
    .IMAGE_WIDTH    (IMAGE_WIDTH    ),
    .PIXEL_WIDTH    (PIXEL_WIDTH    ),
    .WEIGHT_WIDTH   (WEIGHT_WIDTH   )
  ) DUT (
    .px_clk_i  (px_clk_i ),
    .aresetn_i (aresetn_i),

    .s_tdata_i (),
    .s_tvalid_i(),
    .s_tready_o(),

    .m_tdata_o (),
    .m_tvalid_o(),
    .m_tready_i(),

    .treshold_i(),
    .weights_i ()
  );

  initial begin
    aresetn_i <= 1'b0;
    @(posedge px_clk_i);
    aresetn_i <= 1'b1;
  end
endmodule: isp_top_tb