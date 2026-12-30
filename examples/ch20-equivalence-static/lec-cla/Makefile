# Combinational LEC (carry-lookahead vs +) and X-mode policy on informal.
EXAMPLE_LANG  := python
TOP           := run_lec.sh
SOURCES       := run_lec.sh lec.tcl adder_spec.sv adder_cla.sv \
                 xcase_spec.sv xcase_imp.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_lec.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     --top-module adder_cla adder_cla.sv \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     --top-module xcase_imp xcase_imp.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: LEC proves CLA and exposes x_mode free vs gold_zero
include ../../common.mk
