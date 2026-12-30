// pipe_imp_retimed.sv -- 2-stage pipelined implementation with the
// retimed reset value sum_q <= 8'h5A so 8'h5A ^ 8'h5A == 8'h00.
module pipe_imp_retimed (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] y
);
  logic [7:0] sum_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sum_q <= 8'h5A;
      y     <= 8'h00;
    end else begin
      sum_q <= a + b;
      y     <= sum_q ^ 8'h5A;
    end
  end
endmodule
