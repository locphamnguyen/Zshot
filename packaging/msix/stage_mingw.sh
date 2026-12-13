#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Lay out the files of the MSIX package from an MSYS2 UCRT64 build.
#
# usage (MSYS2 UCRT64 shell): stage_mingw.sh <build-dir> <stage-dir>
#
# The build must be configured with -DUSE_PORTABLE_CONFIG=OFF (the package
# folder is read-only) and -DZSHOT_STORE_BUILD=ON. Result:
#   <stage-dir>/bin/zshot.exe, Qt plugins, every DLL it loads from /ucrt64,
#   translations; <stage-dir>/LICENSE, NOTICE (GPLv3 notices).
set -euo pipefail

BUILD="$(cd "$1" && pwd)"
STAGE="$2"
SRC="$(cd "$(dirname "$0")/../.." && pwd)"

rm -rf "$STAGE"
mkdir -p "$STAGE/bin/translations"
cp "$BUILD/src/zshot.exe" "$STAGE/bin/"
windeployqt6 --no-compiler-runtime --no-opengl-sw --no-system-d3d-compiler \
  --dir "$STAGE/bin" "$STAGE/bin/zshot.exe" > /dev/null
cp "$BUILD"/src/Internationalization_*.qm "$STAGE/bin/translations/"

# MinGW runtime and the other DLLs of /ucrt64 that the exe and plugins load
changed=1
while [ "$changed" = 1 ]; do
  changed=0
  while read -r dll; do
    name="$(basename "$dll")"
    if [ ! -f "$STAGE/bin/$name" ]; then
      cp "$dll" "$STAGE/bin/"
      changed=1
    fi
  done < <(find "$STAGE/bin" \( -name '*.exe' -o -name '*.dll' \) -print0 |
    xargs -0 ldd 2>/dev/null |
    awk '/\/ucrt64\/bin\// {print $3}' | sort -u)
done

cp "$SRC/LICENSE" "$SRC/NOTICE" "$STAGE/"
echo "staged $(find "$STAGE" -type f | wc -l) files in $STAGE"
