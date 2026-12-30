// xcase_imp.sv -- synthesized/optimized implementation driving 8'h00.
module xcase_imp (
  input  logic [1:0] sel,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] y
);
  always_comb begin
    case (sel)
      2'd0:    y = a;
      2'd1:    y = b;
      2'd2:    y = a ^ b;
      default: y = 8'h00;
    endcase
  end
endmodule
