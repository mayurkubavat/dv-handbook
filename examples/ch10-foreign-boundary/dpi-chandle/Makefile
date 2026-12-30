# Multi-instance C reference model via chandle + context on sv++.
EXAMPLE_LANG  := python
TOP           := run_dpi_chandle.sh
SOURCES       := run_dpi_chandle.sh tb_dpi_chandle.sv fifo_ref.c
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := verilator --lint-only -Wall --timing --timescale 1ns/1ps \
                     -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-PROCASSINIT \
                     --top-module tb_dpi_chandle tb_dpi_chandle.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: chandle isolates instances; svDpiVersion=1800-2005
include ../../common.mk
