# Formal connectivity verification (direct, muxed, pipelined, buggy).
EXAMPLE_LANG  := python
TOP           := run_conn.sh
SOURCES       := run_conn.sh conn.tcl conn.csv conn_fabric.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_conn.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     --top-module conn_fabric conn_fabric.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: check_conn proved 4 valid paths and caught c_bug
include ../../common.mk
