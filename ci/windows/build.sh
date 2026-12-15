#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Windows packages of Zshot, run by CI on the self-hosted runner `zshot-win`
# (MSYS2 UCRT64 toolchain). One build folder, three variants in a row; only
# the files reading USE_PORTABLE_CONFIG / ZSHOT_STORE_BUILD are recompiled:
#   1. installer  -> Zshot-<ver>-win64.msi        (CPack WIX)
#   2. portable   -> zshot-<ver>-win64.zip        (CPack ZIP)
#   3. Store      -> Zshot_<ver>.0_x64.msix / .msixupload (packaging/msix)
#
# usage (MSYS2 UCRT64 login shell, in the source folder):
#   ci/windows/build.sh <build-dir> <out-dir>
# env: ZSHOT_WIX        folder with candle.exe/light.exe (WiX 3)
#      ZSHOT_SDK_TOOLS  folder with makeappx.exe/makepri.exe/signtool.exe
#      ZSHOT_PYTHON     python with Pillow (MSIX tile images)
set -euo pipefail
export PATH=/ucrt64/bin:/usr/bin:$PATH

SRC=$(pwd)
B=$(cygpath -u "$1")
OUT=$(cygpath -u "$2")
VERSION=$(sed -n 's/^set(FLAMESHOT_VERSION \([0-9.]*\))/\1/p' CMakeLists.txt)
# a cache made from another checkout cannot be reused: start the folder over
if [ -f "$B/CMakeCache.txt" ] &&
  ! grep -qixF "CMAKE_HOME_DIRECTORY:INTERNAL=$(cygpath -m "$SRC")" "$B/CMakeCache.txt"; then
  echo "build folder belongs to another checkout: cleaning $B"
  rm -rf "$B"
fi
mkdir -p "$B" "$OUT"
rm -rf "$B/pkg" "$B/msix-stage"

build() {
  echo "::group::cmake $*"
  cmake -S "$SRC" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DENABLE_IMGUR=OFF "$@" > "$B/configure.log" ||
    { cat "$B/configure.log"; exit 1; }
  cmake --build "$B" -j "${ZSHOT_JOBS:-6}"
  echo "::endgroup::"
}

# 1. installer (.msi)
build -DUSE_PORTABLE_CONFIG=OFF -DZSHOT_STORE_BUILD=OFF
(cd "$B" && PATH="$(cygpath -u "$ZSHOT_WIX"):$PATH" cpack -G WIX -B "$B/pkg")
mv "$B"/pkg/Zshot-*-win64.msi "$OUT/Zshot-$VERSION-win64.msi"

# 2. portable (.zip): config next to the exe
build -DUSE_PORTABLE_CONFIG=ON
(cd "$B" && cpack -G ZIP -B "$B/pkg")
mv "$B"/pkg/zshot-*-win64.zip "$OUT/zshot-$VERSION-win64.zip"

echo "::group::UI language"
cmake --build "$B" --target ui_language_test
"$B/src/ui_language_test.exe" "$B/src/translations"
echo "::endgroup::"

# CLI checks on the portable build (its config stays next to the exe, in $B)
echo "::group::tests/cli_capture.sh"
bash tests/cli_capture.sh "$B/src/zshot.exe" "$B/cli-test" "$B/src/zshot-cli.exe"
echo "::endgroup::"

# 3. Microsoft Store (.msix, unsigned: the Store signs it)
build -DUSE_PORTABLE_CONFIG=OFF -DZSHOT_STORE_BUILD=ON
bash packaging/msix/stage_mingw.sh "$B" "$B/msix-stage"
powershell.exe -NoProfile -ExecutionPolicy Bypass \
  -File "$(cygpath -w packaging/msix/build_msix.ps1)" \
  -StageDir "$(cygpath -w "$B/msix-stage")" -OutDir "$(cygpath -w "$OUT")" \
  -ToolsDir "$ZSHOT_SDK_TOOLS" -Python "$ZSHOT_PYTHON"
rm -rf "$OUT/msix-layout" "$OUT/priconfig.xml"

# the exe of the Store variant runs without MSYS2 on PATH
PATH=/c/Windows/System32 "$B/msix-stage/bin/zshot.exe" --version

cd "$OUT"
sha256sum ./*.msi ./*.zip ./*.msix ./*.msixupload | tee SHA256SUMS
