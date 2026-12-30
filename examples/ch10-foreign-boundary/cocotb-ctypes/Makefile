# Same C golden model loaded via Python ctypes under sv++ cocotb VPI.
EXAMPLE_LANG  := python
TOP           := run_cocotb_ctypes.sh
SOURCES       := run_cocotb_ctypes.sh test_fifo_ctypes.py
PYTHON        := bash
REQUIRES      := svpp
LINT_CMD      := python3 -m py_compile test_fifo_ctypes.py \
                 && echo "lint: no warnings"
EXPECT_OUTPUT := verdict: ctypes C ref caught DUT full=1 at count 15
include ../../common.mk
