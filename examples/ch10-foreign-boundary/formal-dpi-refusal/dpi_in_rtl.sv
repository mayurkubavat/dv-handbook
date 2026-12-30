// dpi_in_rtl.sv -- an RTL module calling an imported DPI-C function.
// A sound formal engine cannot invent a semantics for arbitrary C code;
// informal lower must reject it explicitly rather than returning zero.
module dpi_in_rtl (
  input  logic [7:0] a,
  output logic [7:0] y
);
  import "DPI-C" pure function byte unsigned c_fn(input byte unsigned x);

  always_comb y = c_fn(a);

  always_comb assert (y == a);
endmodule
