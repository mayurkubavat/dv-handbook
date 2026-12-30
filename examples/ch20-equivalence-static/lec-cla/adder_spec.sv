// adder_spec.sv -- behavioral 4-bit unsigned addition reference.
module adder_spec (
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [4:0] sum
);
  assign sum = {1'b0, a} + {1'b0, b};
endmodule
