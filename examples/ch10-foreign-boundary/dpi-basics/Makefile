# Clause 35 DPI-C basics on sv++; Verilator lints the SV in CI.
EXAMPLE_LANG  := python
TOP           := run_dpi_basics.sh
SOURCES       := run_dpi_basics.sh tb_dpi_basics.sv dpi_basics.c
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := verilator --lint-only -Wall --timing --timescale 1ns/1ps \
                     -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-PROCASSINIT \
                     --top-module tb_dpi_basics tb_dpi_basics.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: Clause 35 scalars, directions, strings, alias pass
include ../../common.mk
