# Exact 2-copy self-composition Formal X-Propagation via informal check_xprop.
EXAMPLE_LANG  := python
TOP           := run_xprop.sh
SOURCES       := run_xprop.sh xprop.tcl xprop_dut.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_xprop.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     -Wno-UNUSEDSIGNAL --top-module xprop_dut xprop_dut.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: check_xprop catches unguarded X and clears safe paths
include ../../common.mk
