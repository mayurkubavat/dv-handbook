# 4-state svLogicVecVal/svLogic & --xprop-warn-2state boundary guard on sv++.
EXAMPLE_LANG  := python
TOP           := run_dpi_logic4.sh
SOURCES       := run_dpi_logic4.sh tb_dpi_logic4.sv dpi_logic4.c
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := bash -n run_dpi_logic4.sh \
                 && (if command -v svlang >/dev/null 2>&1; then \
                       svlang check tb_dpi_logic4.sv; fi) \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: svLogicVecVal preserves X/Z; 2-state int warns X-loss
include ../../common.mk
