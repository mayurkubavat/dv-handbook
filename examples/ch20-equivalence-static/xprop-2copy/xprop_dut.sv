// xprop_dut.sv -- reset-less data register guarded by valid_q, plus a
// reconvergent mux with an unreset select (proves X-clean under 2-copy
// self-composition despite 3-valued gate X-pessimism).
module xprop_dut (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       we,
  input  logic [7:0] wdata,
  output logic       valid_q,
  output logic [7:0] data_q,
  output logic [7:0] mux_safe
);
  logic       unreset_sel;
  logic [7:0] masked;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) valid_q <= 1'b0;
    else if (we) valid_q <= 1'b1;
  end

  always_ff @(posedge clk) begin
    if (we) data_q <= wdata;
    unreset_sel <= unreset_sel;
  end

  assign masked   = valid_q ? data_q : 8'h00;
  assign mux_safe = unreset_sel ? masked : masked;
endmodule
