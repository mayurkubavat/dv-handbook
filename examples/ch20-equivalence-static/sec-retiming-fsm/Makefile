# Sequential equivalence (retiming -latency 1 + FSM recoding) on informal.
EXAMPLE_LANG  := python
TOP           := run_sec.sh
SOURCES       := run_sec.sh sec.tcl pipe_spec.sv pipe_imp_naive.sv \
                 pipe_imp_retimed.sv fsm_bin.sv fsm_onehot.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_sec.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     --top-module pipe_imp_retimed pipe_imp_retimed.sv \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     --top-module fsm_onehot fsm_onehot.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: SEC catches naive reset and proves retimed + FSM
include ../../common.mk
