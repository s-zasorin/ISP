module isp_top_tb();

  localparam CONV_SIZE       = 3            ;
  localparam LINE_BUFFER_NUM = CONV_SIZE + 1;
  localparam PIXEL_WIDTH     = 8            ;
  localparam WEIGHT_WIDTH    = 8            ;

  localparam int unsigned IMAGE_WIDTH  = 8;
  localparam int unsigned IMAGE_HEIGHT = 8;
  localparam int unsigned IMAGE_SIZE   = IMAGE_WIDTH * IMAGE_HEIGHT;
  localparam int unsigned WORD_WIDTH   = PIXEL_WIDTH * 3 + 1;

  logic [PIXEL_WIDTH -1:0] red_mem   [IMAGE_SIZE -1:0];
  logic [PIXEL_WIDTH -1:0] green_mem [IMAGE_SIZE -1:0];
  logic [PIXEL_WIDTH -1:0] blue_mem  [IMAGE_SIZE -1:0];
  logic                    hs_mem    [IMAGE_SIZE -1:0];

  logic px_clk_i;
  logic aresetn_i;

  logic [WORD_WIDTH -1:0]   s_tdata ;
  logic                     s_tvalid;
  logic                     s_tready;

  logic                     m_tdata ;
  logic                     m_tvalid;
  logic                     m_tready;

  logic [PIXEL_WIDTH  -1:0] treshold;
  logic [WEIGHT_WIDTH -1:0] weights [CONV_SIZE -1:0][CONV_SIZE -1:0];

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
    $readmemh("../image/input_hex/convert_r.hex" , red_mem  );
    $readmemh("../image/input_hex/convert_g.hex" , green_mem);
    $readmemh("../image/input_hex/convert_b.hex" , blue_mem );
    $readmemh("../image/input_hex/convert_hs.hex", hs_mem   );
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
    .LINE_BUFFER_NUM(LINE_BUFFER_NUM),
    .IMAGE_WIDTH    (IMAGE_WIDTH    ),
    .PIXEL_WIDTH    (PIXEL_WIDTH    ),
    .WEIGHT_WIDTH   (WEIGHT_WIDTH   )
  ) DUT (
    .px_clk_i  (px_clk_i ),
    .aresetn_i (aresetn_i),

    .s_tdata_i (s_tdata  ),
    .s_tvalid_i(s_tvalid ),
    .s_tready_o(s_tready ),

    .m_tdata_o (m_tdata  ),
    .m_tvalid_o(m_tvalid ),
    .m_tready_i(m_tready ),

    .treshold_i(treshold ),
    .weights_i (weights  )
  );

  initial begin
    aresetn_i <= 1'b0;
    s_tvalid  <= 1'b0;
    s_tdata   <= WORD_WIDTH'(0);
    m_tready  <= 1'b0;
    treshold  <= 8'd100;
    in_idx    <= 0;
    @(posedge px_clk_i);
    aresetn_i <= 1'b1;
    repeat (2) @(posedge px_clk_i);

    while (in_idx < IMAGE_SIZE) begin
      @(posedge px_clk_i);
      // {R, G, B, HS} — HS в младшем бите
      s_tdata  <= {red_mem[in_idx], green_mem[in_idx], blue_mem[in_idx], hs_mem[in_idx]};
      s_tvalid <= 1'b1;

      // ждём handshake
      do @(posedge px_clk_i); while (!s_tready);

      in_idx <= in_idx + 1;
    end
  end

  // ------------------------------------------------------------------
  // Приём выходного потока и запись в файл
  // ------------------------------------------------------------------
  int unsigned out_cnt;
  int          fd;

  initial begin
      out_cnt = 0;
      fd = $fopen("../image/output_img/result.txt", "w");
      if (fd == 0) begin
          $display("[TB] ОШИБКА: не могу открыть result.txt для записи");
          $finish;
      end
      $display("[TB] Файл result.txt открыт для записи");
  end

  always @(posedge px_clk_i) begin
      if (~aresetn_i) begin
          m_tready <= 1'b0;
      end else begin
          m_tready <= 1'b1;   // всегда готовы принять
          if (m_tvalid && m_tready) begin
              out_cnt <= out_cnt + 1;
              // пишем бит как символ '0' или '1' + перевод строки
              $fwrite(fd, "%0d\n", m_tdata);
          end
      end
  end

  // ------------------------------------------------------------------
  // Итог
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
  end
endmodule: isp_top_tb