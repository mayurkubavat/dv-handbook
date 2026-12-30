# Formal CSR verification from OpenTitan HJSON (buggy W1C vs 13/13 clean).
EXAMPLE_LANG  := python
TOP           := run_csr.sh
SOURCES       := run_csr.sh csr.tcl regs.hjson csr_buggy.sv csr_fixed.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_csr.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     -Wno-UNUSEDSIGNAL --top-module csr_fixed csr_fixed.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: check_csr caught W1C bug and proved 13/13 clean
include ../../common.mk
