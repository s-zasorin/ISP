module isp_top_tb();

  localparam CONV_SIZE       = 3            ;
  localparam LINE_BUFFER_NUM = CONV_SIZE + 1;
  localparam PIXEL_WIDTH     = 8            ;
  localparam WEIGHT_WIDTH    = 8            ;

  localparam int unsigned IMAGE_WIDTH    = 740;
  localparam int unsigned IMAGE_HEIGHT   = 414;
  localparam int unsigned IMAGE_SIZE     = IMAGE_WIDTH * IMAGE_HEIGHT;
  localparam int unsigned WORD_WIDTH     = PIXEL_WIDTH * 3 + 2;
  localparam int unsigned TRESHOLD_WIDTH = 16;

  logic [PIXEL_WIDTH -1:0] red_mem   [IMAGE_SIZE -1:0];
  logic [PIXEL_WIDTH -1:0] green_mem [IMAGE_SIZE -1:0];
  logic [PIXEL_WIDTH -1:0] blue_mem  [IMAGE_SIZE -1:0];
  logic                    hs_mem    [IMAGE_SIZE -1:0];
  logic                    vs_mem    [IMAGE_SIZE -1:0];

  logic px_clk_i;
  logic aresetn_i;

  logic [WORD_WIDTH -1:0]   s_tdata ;
  logic                     s_tvalid;
  logic                     s_tready;

  logic                     m_tdata ;
  logic                     m_tvalid;
  logic                     m_tready;

  logic        [TRESHOLD_WIDTH-1:0] treshold;
  logic signed [WEIGHT_WIDTH  -1:0] weights [CONV_SIZE -1:0][CONV_SIZE -1:0];
  logic                             work_enable_i;

  integer in_idx;
  initial begin
    weights[0][0] <= 'hff;
    weights[0][1] <= 'hff;
    weights[0][2] <= 'hff;
    weights[1][0] <= 'hff;
    weights[1][1] <= 'h8 ;
    weights[1][2] <= 'hff;
    weights[2][0] <= 'hff;
    weights[2][1] <= 'hff;
    weights[2][2] <= 'hff;
  end

  initial begin
    $readmemh("convert_r.mem" , red_mem  );
    $readmemh("convert_g.mem" , green_mem);
    $readmemh("convert_b.mem" , blue_mem );
    $readmemh("convert_hs.mem", hs_mem   );
    $readmemh("convert_vs.mem", vs_mem   );
  end

  initial begin
    px_clk_i <= 1'b0;
    forever begin
      #5;
      px_clk_i <= ~px_clk_i;
    end
  end

  isp_top #(
    .CONV_SIZE      (CONV_SIZE      ),
    .IMAGE_WIDTH    (IMAGE_WIDTH    ),
    .PIXEL_WIDTH    (PIXEL_WIDTH    ),
    .WEIGHT_WIDTH   (WEIGHT_WIDTH   ),
    .TRESHOLD_WIDTH (TRESHOLD_WIDTH )
  ) DUT (
    .px_clk_i     (px_clk_i     ),
    .aresetn_i    (aresetn_i    ),

    .s_tdata_i    (s_tdata      ),
    .s_tvalid_i   (s_tvalid     ),
    .s_tready_o   (s_tready     ),

    .m_tdata_o    (m_tdata      ),
    .m_tvalid_o   (m_tvalid     ),
    .m_tready_i   (m_tready     ),

    .treshold_i   (treshold     ),
    .weights_i    (weights      ),
    .work_enable_i(work_enable_i)
  );

  initial begin
    aresetn_i <= 1'b0;
    s_tvalid  <= 1'b0;
    work_enable_i <= 1'b0;
    s_tdata   <= WORD_WIDTH'(0);
    m_tready  <= 1'b0;
    treshold  <= 'd0;
    in_idx    <= 0;
    @(posedge px_clk_i);
    aresetn_i <= 1'b1;
    repeat (2) @(posedge px_clk_i);
    work_enable_i <= 1'b1;
    @(posedge px_clk_i);
    while (in_idx < IMAGE_SIZE) begin
      // {R, G, B, HS} — HS в младшем бите
      s_tdata  <= {red_mem[in_idx], green_mem[in_idx], blue_mem[in_idx], hs_mem[in_idx], vs_mem[in_idx]};
      s_tvalid <= 1'b1;

      // ждём handshake
      do @(posedge px_clk_i); while (!s_tready);

      in_idx <= in_idx + 1;
    end
    s_tvalid <= 1'b0;
  end

  // ------------------------------------------------------------------
  // Приём выходного потока и запись в файл
  // ------------------------------------------------------------------
  int unsigned out_cnt;
  int          fd;

  initial begin
      out_cnt = 0;
      fd = $fopen("result.txt", "w");
      if (fd == 0) begin
          $display("[TB] Don't find output file for result");
          $finish;
      end
      $display("[TB] Output file has been opened for write");
  end

  always @(posedge px_clk_i) begin
      if (~aresetn_i) begin
          m_tready <= 1'b0;
      end else begin
          m_tready <= (out_cnt < IMAGE_SIZE);   // всегда готовы принять
          if (m_tvalid && m_tready) begin
              out_cnt <= out_cnt + 1;
              // пишем бит как символ '0' или '1' + перевод строки
              $fwrite(fd, "%0d\n", m_tdata);
          end
      end
  end

  // ------------------------------------------------------------------
  // �?тог
  // ------------------------------------------------------------------
  final begin
      $fclose(fd);
      $display("=========================================");
      $display("[TB] Входных пикселей : %0d", in_idx);
      $display("[TB] Выходных битов   : %0d", out_cnt);
      $display("[TB] Файл             : result.txt");
      if (in_idx == IMAGE_SIZE)
          $display("[TB] Вход подан полностью");
      else
          $display("[TB] ВХОД ПОДАН НЕ ПОЛНОСТЬЮ");
      $display("=========================================");
      if (out_cnt == IMAGE_SIZE)
        $finish();
  end
endmodule: isp_top_tb