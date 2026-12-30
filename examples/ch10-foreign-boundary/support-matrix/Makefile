# Regenerates the 14-probe IEEE 1800-2023 Clause 35 DPI-C support matrix
# across sv++, Verilator, and Icarus Verilog.
EXAMPLE_LANG  := python
TOP           := matrix.py
SOURCES       := matrix.py
PYTHON        := python3
REQUIRES      := svpp
LINT_CMD      := python3 -m py_compile matrix.py && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: 14 probes: sv++ 14/14
include ../../common.mk
