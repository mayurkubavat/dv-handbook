#!/usr/bin/env bash
# run_dpi_chandle.sh -- build fifo_ref.c against svdpi.h and run on sv++.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
SVPP_BIN="$HOME/Silicon/git/svpp/out/build/release/apps/svpp/svpp"
SVPP="${SVPP:-$([ -x "$SVPP_BIN" ] && echo "$SVPP_BIN" || echo svpp)}"
SVDPI_INC="${SVDPI_INC:-$HOME/Silicon/git/svpp/libs/svpp_dpi/include/svpp/dpi}"
EXT=$([ "$(uname -s)" = "Darwin" ] && echo dylib || echo so)
LDFLAG=""
[ "$(uname -s)" = "Darwin" ] && LDFLAG="-undefined dynamic_lookup"
cc -shared -fPIC -I"$SVDPI_INC" $LDFLAG fifo_ref.c -o "build/libfifo_ref.$EXT"
"$SVPP" -sv_lib "build/libfifo_ref.$EXT" --top tb_dpi_chandle \
    tb_dpi_chandle.sv
