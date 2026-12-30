// tb_fifo_dpi.sv -- checks the 16-entry FIFO (fifo.sv) against the C
// golden model (fifo_ref.c) via DPI-C chandle. Catches full-at-15.
module tb_fifo_dpi;
  import "DPI-C" function chandle fifo_create(input int depth);
  import "DPI-C" function void    fifo_destroy(input chandle h);
  import "DPI-C" function int     fifo_push(
    input chandle h, input byte unsigned v);
  import "DPI-C" function int     fifo_count(input chandle h);

  logic       clk = 0;
  logic       rst_n = 0;
  logic       wr_en = 0, rd_en = 0;
  logic [7:0] wr_data = 8'h00, rd_data;
  logic       full, empty;

  always #5 clk = ~clk;

  fifo #(.DEPTH(16), .WIDTH(8)) dut (
    .clk(clk), .rst_n(rst_n),
    .wr_en(wr_en), .wr_data(wr_data),
    .rd_en(rd_en), .rd_data(rd_data),
    .full(full), .empty(empty)
  );

  initial begin
    automatic chandle ref_h = fifo_create(16);
    automatic int i, ref_cnt, ref_full, caught = 0;

    @(posedge clk); @(posedge clk);
    rst_n <= 1'b1;
    @(posedge clk);

    for (i = 0; i < 16; i++) begin
      wr_en   <= 1'b1;
      wr_data <= 8'(8'hA0 + i);
      @(posedge clk);
      wr_en   <= 1'b0;
      void'(fifo_push(ref_h, 8'(8'hA0 + i)));
      @(posedge clk);
      ref_cnt  = fifo_count(ref_h);
      ref_full = (ref_cnt == 16) ? 1 : 0;
      if (full !== ref_full[0]) begin
        $display("mismatch at push %0d: DUT full=%0b, C ref full=%0d",
                 ref_cnt, full, ref_full);
        caught = 1;
        break;
      end
    end
    fifo_destroy(ref_h);
    if (caught == 0) $fatal(1, "expected 16-entry FIFO full-at-15 bug");
    $display("verdict: DPI-C C ref caught DUT full=1 at count 15");
    $finish;
  end
endmodule
