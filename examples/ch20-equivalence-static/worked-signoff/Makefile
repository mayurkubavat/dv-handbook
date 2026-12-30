# End-to-end static + formal sign-off (lint, setup, xprop, csr, conn, sec).
# Optional svlang on PATH reproduces step 0 identically.
EXAMPLE_LANG  := python
TOP           := run_signoff.sh
SOURCES       := run_signoff.sh signoff.tcl subsys_regs.hjson \
                 subsys_conn.csv subsys_spec.sv subsys_opt.sv
PYTHON        := bash
REQUIRES      := informal
LINT_CMD      := bash -n run_signoff.sh \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     -Wno-UNUSEDSIGNAL --top-module subsys_spec subsys_spec.sv \
                 && verilator --lint-only -Wall -Wno-DECLFILENAME \
                     -Wno-UNUSEDSIGNAL --top-module subsys_opt subsys_opt.sv \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: sign-off clean (xprop=1/1 csr=13/13 conn=2/2 sec=4/4)
include ../../common.mk
