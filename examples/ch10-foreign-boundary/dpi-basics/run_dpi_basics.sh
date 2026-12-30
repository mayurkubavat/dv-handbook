#!/usr/bin/env bash
# run_dpi_basics.sh -- build dpi_basics.c as a shared library and run
# tb_dpi_basics.sv on sv++.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
SVPP_BIN="$HOME/Silicon/git/svpp/out/build/release/apps/svpp/svpp"
SVPP="${SVPP:-$([ -x "$SVPP_BIN" ] && echo "$SVPP_BIN" || echo svpp)}"
EXT=$([ "$(uname -s)" = "Darwin" ] && echo dylib || echo so)
cc -shared -fPIC dpi_basics.c -o "build/libdpi_basics.$EXT"
"$SVPP" -sv_lib "build/libdpi_basics.$EXT" --top tb_dpi_basics \
    tb_dpi_basics.sv
