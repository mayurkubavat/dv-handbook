// pipe_imp_naive.sv -- 2-stage pipelined implementation with a naive
// zero reset on sum_q; produces 8'h5A on cycle 2 instead of 8'h00.
module pipe_imp_naive (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] y
);
  logic [7:0] sum_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sum_q <= 8'h00;
      y     <= 8'h00;
    end else begin
      sum_q <= a + b;
      y     <= sum_q ^ 8'h5A;
    end
  end
endmodule
