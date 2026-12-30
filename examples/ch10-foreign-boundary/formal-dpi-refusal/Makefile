# Verifies fail-closed formal rejection of import "DPI-C" in informal.
EXAMPLE_LANG  := python
TOP           := run_refusal.sh
SOURCES       := run_refusal.sh dpi_in_rtl.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := verilator --lint-only -Wall --timing --timescale 1ns/1ps \
                     -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-PROCASSINIT \
                     --top-module dpi_in_rtl dpi_in_rtl.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: formal lowering failed closed on DPI-C import
include ../../common.mk
