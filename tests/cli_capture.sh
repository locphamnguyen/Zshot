#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Non-interactive checks of the capture commands, run by CI on Linux and
# Windows. Qt's offscreen platform gives one virtual 1920x1080 screen, so no
# display is needed and nothing shows on a real screen.
#
#   screen -p   on one monitor saves the file and exits 0     (issue #13)
#   full --raw  writes a valid PNG to stdout (no \r\n added)  (issue #14)
#
# usage: tests/cli_capture.sh <zshot-executable> <scratch-dir> [zshot-cli.exe]
# The optional third argument is the Windows console wrapper: its relay of
# the child's stdout must keep the PNG bytes as they are too.
# Run it with a portable build (config next to the exe) or with HOME set to
# a scratch folder, so it never reads or writes a real user's settings.
set -euo pipefail
ZSHOT=$1
T=$2
CLI=${3:-}
mkdir -p "$T"
export QT_QPA_PLATFORM=offscreen
fail=0

png_ok() { # <file>: PNG signature at the start, IEND chunk at the end
  [ -s "$1" ] &&
    [ "$(head -c 8 "$1" | od -An -tx1 | tr -d ' \n')" = 89504e470d0a1a0a ] &&
    [ "$(tail -c 8 "$1" | od -An -tx1 | tr -d ' \n')" = 49454e44ae426082 ]
}

check() { # <name> <exit code> <file>
  if [ "$2" -eq 0 ] && png_ok "$3"; then
    echo "ok   $1"
  else
    echo "FAIL $1 (exit $2, $(head -c 8 "$3" 2>/dev/null | od -An -tx1))"
    fail=1
  fi
}

rm -f "$T"/*.png

rc=0; "$ZSHOT" screen -p "$T/screen.png" || rc=$?
check "screen -p (no -n, one monitor)" "$rc" "$T/screen.png"

rc=0; "$ZSHOT" screen -n 0 -p "$T/screen-n0.png" || rc=$?
check "screen -n 0 -p" "$rc" "$T/screen-n0.png"

rc=0; "$ZSHOT" full --raw > "$T/raw.png" || rc=$?
check "full --raw > file" "$rc" "$T/raw.png"

if [ -n "$CLI" ]; then
  rc=0; "$CLI" full --raw > "$T/raw-cli.png" || rc=$?
  check "zshot-cli full --raw > file" "$rc" "$T/raw-cli.png"
fi

exit $fail
