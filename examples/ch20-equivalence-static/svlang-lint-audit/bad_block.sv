// bad_block.sv -- four families of static/structural RTL defects (nine
// RTL lint rules) caught by svlang lint without running simulation.
module bad_block (
  input  logic       clk_a,
  input  logic       clk_b,
  input  logic       rst_n,
  input  logic [7:0] d_in,
  input  logic [1:0] sel,
  output logic [7:0] q_cdc,
  output bit   [7:0] q_2state,
  output logic       eq_x
);
  typedef enum logic [1:0] {
    S_IDLE = 2'd0, S_RUN = 2'd1, S_STUCK = 2'd2, S_DEAD = 2'd3
  } st_e;
  st_e        state;
  logic [7:0] reg_a, reg_b, unreset_r;

  always_ff @(posedge clk_a or negedge rst_n) begin
    if (!rst_n) begin
      reg_a <= 8'h00;
      state <= S_IDLE;
    end else begin
      reg_a     <= d_in;
      unreset_r <= d_in;
      case (state)
        S_IDLE:  state <= S_RUN;
        S_RUN:   state <= S_STUCK;
        S_STUCK: state <= S_STUCK;
        default: state <= S_IDLE;
      endcase
    end
  end

  always_ff @(posedge clk_b or negedge rst_n) begin
    if (!rst_n) reg_b <= 8'h00;
    else        reg_b <= reg_a;
  end

  assign q_cdc    = reg_b;
  assign q_2state = reg_a;

  always_comb begin
    casex (sel)
      2'b1x:   eq_x = (d_in == 8'hxx);
      default: eq_x = 1'b0;
    endcase
  end
endmodule
