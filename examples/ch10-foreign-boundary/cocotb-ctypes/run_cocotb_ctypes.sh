#!/usr/bin/env bash
# run_cocotb_ctypes.sh -- build fifo_ref.c and run cocotb on sv++ cocotb.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
SVPP_BIN="$HOME/Silicon/git/svpp/out/build/release/apps/svpp/svpp"
SVPP="${SVPP:-$([ -x "$SVPP_BIN" ] && echo "$SVPP_BIN" || echo svpp)}"
SVDPI_INC="${SVDPI_INC:-$HOME/Silicon/git/svpp/libs/svpp_dpi/include/svpp/dpi}"
EXT=$([ "$(uname -s)" = "Darwin" ] && echo dylib || echo so)
LDFLAG=""
[ "$(uname -s)" = "Darwin" ] && LDFLAG="-undefined dynamic_lookup"
cc -shared -fPIC -I"$SVDPI_INC" $LDFLAG ../dpi-chandle/fifo_ref.c \
    -o "build/libfifo_ref.$EXT"
"$SVPP" cocotb ../../ch01-what-is-dv/rtl/fifo.sv --top fifo \
    --module test_fifo_ctypes --pythonpath . 2>&1 \
  | grep -E "Running on svpp|mismatch at push|verdict:|TESTS=" \
  | sed -E 's/^ +[0-9.-]+ns INFO +[^ ]+ +//; s/^[[:space:]]+//; s/ {2,}/ /g'
