// pipe_spec.sv -- single-stage reference datapath: y <= (a + b) ^ 8'h5A.
module pipe_spec (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] y
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) y <= 8'h00;
    else        y <= (a + b) ^ 8'h5A;
  end
endmodule
