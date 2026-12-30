#!/usr/bin/env bash
# run_fifo_dpi.sh -- compile fifo_ref.c and run tb_fifo_dpi.sv on sv++.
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
"$SVPP" -sv_lib "build/libfifo_ref.$EXT" --top tb_fifo_dpi \
    ../../ch01-what-is-dv/rtl/fifo.sv tb_fifo_dpi.sv
