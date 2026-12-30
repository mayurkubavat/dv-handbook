// subsys_spec.sv -- CSR-controlled byte-transform subsystem:
// LOCK (RW0C), MASK (RW, regwen LOCK), BYPASS (RW), plus a valid-gated
// unreset datapath register and a muxed bypass output.
module subsys_spec (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [7:0]  addr,
  input  logic        we,
  input  logic        re,
  input  logic [31:0] wdata,
  output logic [31:0] rdata,
  input  logic        in_valid,
  input  logic [7:0]  in_data,
  output logic        out_valid,
  output logic [7:0]  out_data,
  output logic [7:0]  dbg_mux
);
  logic       lock_q;
  logic [7:0] mask_q;
  logic       bypass_q;
  logic [7:0] data_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      lock_q    <= 1'b1;
      mask_q    <= 8'h5A;
      bypass_q  <= 1'b0;
      out_valid <= 1'b0;
    end else begin
      if (we) begin
        case (addr)
          8'h00: lock_q   <= lock_q & wdata[0];
          8'h04: if (lock_q) mask_q <= wdata[7:0];
          8'h08: bypass_q <= wdata[0];
          default: ;
        endcase
      end
      out_valid <= in_valid;
    end
  end

  // Intentionally unreset datapath register; qualified by out_valid.
  always_ff @(posedge clk) begin
    if (in_valid) data_q <= bypass_q ? in_data : (in_data ^ mask_q);
  end

  assign out_data = data_q;
  assign dbg_mux  = bypass_q ? in_data : mask_q;

  always_comb begin
    rdata = 32'h0;
    if (re && !we) begin
      case (addr)
        8'h00:   rdata = {31'h0, lock_q};
        8'h04:   rdata = {24'h0, mask_q};
        8'h08:   rdata = {31'h0, bypass_q};
        default: rdata = 32'h0;
      endcase
    end
  end
endmodule
