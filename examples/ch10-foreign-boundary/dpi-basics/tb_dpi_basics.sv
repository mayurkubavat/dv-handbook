// tb_dpi_basics.sv -- IEEE 1800-2023 Clause 35 scalar types, directions,
// strings, and C identifier aliasing exercised across the DPI-C boundary.
module tb_dpi_basics;
  import "DPI-C" pure function int dpi_add(input int a, input int b);
  import "DPI-C" pure function int dpi_check_widths(
    input byte b, input byte unsigned bu, input shortint s,
    input longint l, input longint unsigned lu, input real r);
  import "DPI-C" function void dpi_scale(
    input int x, output int tripled, inout int accum);
  import "DPI-C" function string dpi_tag(
    input string in_s, output string out_s);
  import "DPI-C" pure c_mul7 = function int sv_mul7(input int x);

  initial begin
    automatic int sum = dpi_add(-5, 3);
    automatic int wok = dpi_check_widths(
      -8'sd128, 8'd255, -16'sd32000,
      -64'sd1000000000000, 64'hFEDC_BA98_7654_3210, 3.14159);
    automatic int tri_v = 0, acc_v = 10;
    automatic string ret_s, out_s;
    automatic int aliased = sv_mul7(6);

    dpi_scale(4, tri_v, acc_v);
    ret_s = dpi_tag("pkt", out_s);
    $display("pure add(-5, 3)       : %0d", sum);
    $display("scalar widths ok      : %0d", wok);
    $display("dirs tripled=%0d acc=%0d", tri_v, acc_v);
    $display("strings ret=%s out=%s", ret_s, out_s);
    $display("c alias sv_mul7(6)    : %0d", aliased);
    if (sum !== -2 || wok !== 1 || tri_v !== 12 || acc_v !== 14 ||
        ret_s != "c:pkt" || out_s != "ack" || aliased !== 42)
      $fatal(1, "DPI-C scalar/direction/string mismatch");
    $display("verdict: Clause 35 scalars, directions, strings, alias pass");
    $finish;
  end
endmodule
