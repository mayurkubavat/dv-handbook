// tb_dpi_chandle.sv -- contrasts a shared C global (corrupted by two
// instances) with opaque chandle handles and IEEE 1800 context queries.
module tb_dpi_chandle;
  import "DPI-C" function void global_reset();
  import "DPI-C" function void global_push(input byte unsigned v);
  import "DPI-C" function byte unsigned global_pop();

  import "DPI-C" function chandle fifo_create(input int depth);
  import "DPI-C" function void    fifo_destroy(input chandle h);
  import "DPI-C" function int     fifo_push(
    input chandle h, input byte unsigned v);
  import "DPI-C" function int     fifo_pop(
    input chandle h, output byte unsigned out);
  import "DPI-C" function int     fifo_count(input chandle h);
  import "DPI-C" context function int fifo_context_info(
    output string scope_out, output string ver_out);

  initial begin
    automatic byte unsigned g0, g1, c0, c1;
    automatic chandle m0, m1;
    automatic string sc_name, dpi_ver;
    automatic int ok0, ok1, sc_ok;

    // 1. Shared global: channel B steals channel A's byte.
    global_reset();
    global_push(8'hA1);
    global_push(8'hB2);
    g1 = global_pop();                   // channel B expected B2, gets A1
    g0 = global_pop();
    $display("global bug  : chB got %02h (expected B2), chA got %02h",
             g1, g0);

    // 2. Opaque chandle: each channel owns its own heap state.
    m0 = fifo_create(16);
    m1 = fifo_create(16);
    void'(fifo_push(m0, 8'hA1));
    void'(fifo_push(m1, 8'hB2));
    ok1 = fifo_pop(m1, c1);
    ok0 = fifo_pop(m0, c0);
    sc_ok = fifo_context_info(sc_name, dpi_ver);
    $display("chandle ok  : chB got %02h, chA got %02h, rem=%0d",
             c1, c0, fifo_count(m0) + fifo_count(m1));
    $display("context info: scope=%s svDpiVersion=%s", sc_name, dpi_ver);
    fifo_destroy(m0);
    fifo_destroy(m1);

    if (g1 !== 8'hA1 || ok0 == 0 || ok1 == 0 || c0 !== 8'hA1 ||
        c1 !== 8'hB2 || sc_ok == 0 || dpi_ver != "1800-2005")
      $fatal(1, "chandle/context check failed");
    $display("verdict: chandle isolates instances; svDpiVersion=1800-2005");
    $finish;
  end
endmodule
