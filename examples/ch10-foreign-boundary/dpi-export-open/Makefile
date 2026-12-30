# Export DPI-C function/task, wide vectors, and open arrays on sv++.
EXAMPLE_LANG  := python
TOP           := run_dpi_export_open.sh
SOURCES       := run_dpi_export_open.sh tb_dpi_export_open.sv dpi_export_open.c
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := bash -n run_dpi_export_open.sh \
                 && (if command -v svlang >/dev/null 2>&1; then \
                       svlang check tb_dpi_export_open.sv; fi) \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: export fn/task, wide vectors, and open arrays pass
include ../../common.mk
