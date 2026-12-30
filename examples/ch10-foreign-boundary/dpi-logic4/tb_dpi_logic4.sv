// tb_dpi_logic4.sv -- contrasts silent 4-state -> 2-state X truncation
// (caught by sv++ --xprop-warn-2state) with lossless svLogicVecVal
// aval/bval and scalar svLogic round-trips (IEEE 1800-2023 §38.15, H, I).
module tb_dpi_logic4;
  import "DPI-C" function int dpi_2state_add1(input int x);
  import "DPI-C" function int dpi_logic4_roundtrip(
    input logic [7:0] a, output logic [7:0] b);
  import "DPI-C" function int dpi_scalar_logic(
    input logic v0, input logic v1, input logic vz, input logic vx,
    output logic oz);

  logic [31:0] dirty_word = 32'h0000_00xx;

  initial begin
    automatic int coerced = dpi_2state_add1(dirty_word);
    automatic logic [7:0] in4 = 8'b10xz_01zx, out4;
    automatic logic oz;
    automatic int ok4 = dpi_logic4_roundtrip(in4, out4);
    automatic int oks = dpi_scalar_logic(1'b0, 1'b1, 1'bz, 1'bx, oz);

    $display("2-state dpi(32'hxx)+1 : %0d (X collapsed to 0)", coerced);
    $display("4-state out logic[7:0]: %8b (expected xz10xz01)", out4);
    $display("4-state scalar out    : %b (expected z)", oz);
    if (ok4 == 0 || out4 !== 8'bxz10_xz01 || oks == 0 || oz !== 1'bz)
      $fatal(1, "4-state DPI-C round-trip failed");
    $display("verdict: svLogicVecVal preserves X/Z; 2-state int warns X-loss");
    $finish;
  end
endmodule
