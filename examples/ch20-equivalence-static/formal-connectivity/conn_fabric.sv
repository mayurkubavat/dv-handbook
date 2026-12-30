// conn_fabric.sv -- small interconnect slice with direct, muxed,
// 1-cycle pipelined, and deliberately bit-rotated (buggy) paths.
module conn_fabric (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       sel,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] y_direct,
  output logic [7:0] y_mux,
  output logic [7:0] y_pipe,
  output logic [7:0] y_bug
);
  assign y_direct = a;
  assign y_mux    = sel ? b : a;
  assign y_bug    = {a[6:0], a[7]};

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) y_pipe <= 8'h00;
    else        y_pipe <= a;
  end
endmodule
