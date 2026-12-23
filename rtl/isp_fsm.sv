module isp_fsm (
  input  logic clk_i        ,
  input  logic aresetn_i    ,

  input  logic conv_start_i ,
  input  logic recover_en_i ,
  input  logic work_enable_i,
  input  logic vs_i         ,

  output logic state_conv_o,
  output logic state_init_o,
  output logic state_fill_o,
  output logic state_recover_o
);

  typedef enum logic [2:0] {
    IDLE    = 3'b000,
    INIT    = 3'b001,
    FILL    = 3'b010,
    CONV    = 3'b011,
    RECOVER = 3'b100
  } isp_state_t;

  isp_state_t next, state_ff;

  always_ff @(posedge clk_i or negedge aresetn_i)
    if (~aresetn_i)
      state_ff <= IDLE;
    else
      state_ff <= next;

  always_comb begin
    next = state_ff;

    case (state_ff)
      IDLE:                         next = INIT   ;
      INIT: if      (work_enable_i) next = FILL   ;
      FILL: if      (conv_start_i ) next = CONV   ;
      CONV: if      (recover_en_i ) next = RECOVER;
            else if (vs_i         ) next = IDLE   ;
      RECOVER:                      next = CONV   ;
    endcase
  end

  assign state_conv_o    = (state_ff == CONV);
  assign state_fill_o    = (state_ff == FILL);
  assign state_init_o    = (state_ff == INIT);
  assign state_recover_o = (state_ff == RECOVER);

endmodule: isp_fsm