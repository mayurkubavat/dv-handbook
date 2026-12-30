// good_block.sv -- repaired version of bad_block.sv that passes
// svlang lint with zero findings.
module good_block (
  input  logic       clk_a,
  input  logic       rst_n,
  input  logic       go,
  input  logic       done,
  input  logic [7:0] d_in,
  input  logic [1:0] sel,
  output logic [7:0] q_out,
  output logic       eq_match
);
  typedef enum logic [1:0] {
    S_IDLE = 2'd0, S_RUN = 2'd1, S_HOLD = 2'd2
  } st_e;
  st_e        state;
  logic [7:0] reg_a, unreset_r;

  always_ff @(posedge clk_a or negedge rst_n) begin
    if (!rst_n) begin
      reg_a <= 8'h00;
      state <= S_IDLE;
    end else begin
      reg_a <= d_in;
      case (state)
        S_IDLE: state <= go   ? S_RUN  : S_IDLE;
        S_RUN:  state <= done ? S_HOLD : S_RUN;
        S_HOLD: state <= done ? S_IDLE : S_HOLD;
        default: state <= S_IDLE;
      endcase
    end
  end

  always_ff @(posedge clk_a) begin
    unreset_r <= d_in;
  end

  assign q_out = (state == S_HOLD) ? unreset_r : reg_a;

  always_comb begin
    casez (sel)
      2'b1?:   eq_match = (d_in == 8'hA5);
      default: eq_match = 1'b0;
    endcase
  end
endmodule
