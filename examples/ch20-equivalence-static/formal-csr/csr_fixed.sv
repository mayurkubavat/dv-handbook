// csr_fixed.sv -- repaired 32-bit CSR bank: LOCK (RW0C), CTRL (RW gated
// by regwen LOCK), and STATUS (RW1C: status_q & ~wdata[7:0]).
module csr_fixed (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [7:0]  addr,
  input  logic        we,
  input  logic        re,
  input  logic [31:0] wdata,
  output logic [31:0] rdata
);
  logic       lock_q;
  logic [7:0] ctrl_q;
  logic [7:0] status_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      lock_q   <= 1'b1;
      ctrl_q   <= 8'h05;
      status_q <= 8'h0F;
    end else if (we) begin
      case (addr)
        8'h00: lock_q   <= lock_q & wdata[0];
        8'h04: if (lock_q) ctrl_q <= wdata[7:0];
        8'h08: status_q <= status_q & ~wdata[7:0];
        default: ;
      endcase
    end
  end

  always_comb begin
    rdata = 32'h0;
    if (re && !we) begin
      case (addr)
        8'h00:   rdata = {31'h0, lock_q};
        8'h04:   rdata = {24'h0, ctrl_q};
        8'h08:   rdata = {24'h0, status_q};
        default: rdata = 32'h0;
      endcase
    end
  end
endmodule
