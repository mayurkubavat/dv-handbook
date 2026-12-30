// fsm_onehot.sv -- 3-state control FSM recoded into 3-bit one-hot form.
module fsm_onehot (
  input  logic clk,
  input  logic rst_n,
  input  logic go,
  input  logic done,
  output logic busy,
  output logic valid
);
  logic [2:0] oh;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) oh <= 3'b001;
    else begin
      oh[0] <= (oh[0] & ~go) | oh[2];
      oh[1] <= (oh[0] &  go) | (oh[1] & ~done);
      oh[2] <= (oh[1] &  done);
    end
  end

  assign busy  = oh[1];
  assign valid = oh[2];
endmodule
