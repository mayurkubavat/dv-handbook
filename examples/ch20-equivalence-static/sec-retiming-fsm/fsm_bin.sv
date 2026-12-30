// fsm_bin.sv -- 3-state control FSM using compact 2-bit binary encoding.
module fsm_bin (
  input  logic clk,
  input  logic rst_n,
  input  logic go,
  input  logic done,
  output logic busy,
  output logic valid
);
  typedef enum logic [1:0] { S0 = 2'd0, S1 = 2'd1, S2 = 2'd2 } st_e;
  st_e st;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) st <= S0;
    else begin
      case (st)
        S0:      if (go)   st <= S1;
        S1:      if (done) st <= S2;
        S2:                st <= S0;
        default:           st <= S0;
      endcase
    end
  end

  assign busy  = (st == S1);
  assign valid = (st == S2);
endmodule
