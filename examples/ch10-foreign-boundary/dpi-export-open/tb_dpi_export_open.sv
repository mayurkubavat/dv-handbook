// tb_dpi_export_open.sv -- export "DPI-C" function and time-consuming
// task invoked directly from C, beside 128-bit svBitVecVal, packed
// struct, and open array arguments.
module tb_dpi_export_open;
  typedef struct packed { byte unsigned hi; byte unsigned lo; } pair_t;

  export "DPI-C" function sv_cb_mul;
  export "DPI-C" task     sv_wait_add;

  import "DPI-C" context function int c_invoke_fn(input int x);
  import "DPI-C" context task     c_invoke_task(
    input int x, output int res);
  import "DPI-C" pure function int c_check_wide_and_struct(
    input bit [127:0] w, input pair_t p);
  import "DPI-C" pure function int c_sum_open_array(input int a[]);

  function int sv_cb_mul(input int x);
    return x * 6;
  endfunction

  task sv_wait_add(input int x, output int res);
    #10;
    res = x + 5;
  endtask

  initial begin
    automatic int fn_r = c_invoke_fn(7);
    automatic int tk_r = 0;
    automatic bit [127:0] w128 = 128'hDDEEFF00_99AABBCC_55667788_11223344;
    automatic pair_t p = '{hi: 8'hA5, lo: 8'h5A};
    automatic int arr[4] = '{10, 20, 30, 40};
    automatic int ws_ok = c_check_wide_and_struct(w128, p);
    automatic int arr_sum = c_sum_open_array(arr);

    c_invoke_task(10, tk_r);
    $display("export function cb  : %0d (expected 43)", fn_r);
    $display("export task cb      : %0d at t=%0t (expected 15 at t=10)",
             tk_r, $time);
    $display("wide128+pstruct ok  : %0d", ws_ok);
    $display("open array sum      : %0d (expected 100)", arr_sum);
    if (fn_r !== 43 || tk_r !== 15 || $time != 10 ||
        ws_ok !== 1 || arr_sum !== 100)
      $fatal(1, "export/open-array check failed");
    $display("verdict: export fn/task, wide vectors, and open arrays pass");
    $finish;
  end
endmodule
