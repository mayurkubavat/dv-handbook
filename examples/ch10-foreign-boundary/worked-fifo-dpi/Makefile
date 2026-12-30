# Worked example: Ch. 1 FIFO verified by C golden model via DPI-C on sv++.
EXAMPLE_LANG  := python
TOP           := run_fifo_dpi.sh
SOURCES       := run_fifo_dpi.sh tb_fifo_dpi.sv
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := verilator --lint-only -Wall --timing --timescale 1ns/1ps \
                     -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-PROCASSINIT \
                     --top-module tb_fifo_dpi \
                     ../../ch01-what-is-dv/rtl/fifo.sv tb_fifo_dpi.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: DPI-C C ref caught DUT full=1 at count 15
include ../../common.mk
