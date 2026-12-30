// adder_cla.sv -- carry-lookahead implementation of 4-bit addition.
module adder_cla (
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [4:0] sum
);
  logic [3:0] p, g;
  logic [4:0] c;

  assign p    = a ^ b;
  assign g    = a & b;
  assign c[0] = 1'b0;
  assign c[1] = g[0];
  assign c[2] = g[1] | (p[1] & g[0]);
  assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]);
  assign c[4] = g[3] | (p[3] & c[3]);
  assign sum  = {c[4], p ^ c[3:0]};
endmodule
