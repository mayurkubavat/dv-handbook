# Static lint and structural CDC/FSM/reset/X audit via svlang lint.
EXAMPLE_LANG  := python
TOP           := run_lint_audit.sh
SOURCES       := run_lint_audit.sh bad_block.sv good_block.sv
PYTHON        := bash
REQUIRES      := svlang
LINT_CMD      := bash -n run_lint_audit.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     -Wno-UNUSEDSIGNAL -Wno-CASEX --top-module good_block \
                     good_block.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: svlang lint caught 9 RTL rules on bad_block, 0 on good
include ../../common.mk
