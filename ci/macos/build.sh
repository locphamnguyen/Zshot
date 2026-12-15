#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build zshot.app for one architecture on the self-hosted Mac runner
# `zshot-mac`. Qt is the official universal build (aqtinstall) and cmake/ninja
# come from a venv, all under $ZSHOT_MAC_TOOLS (no Homebrew needed).
# usage: ci/macos/build.sh <arm64|x86_64> <build-dir>
set -euo pipefail
ARCH=$1
B=$2
T=${ZSHOT_MAC_TOOLS:?set ZSHOT_MAC_TOOLS}
QT=$(ls -d "$T"/qt/6.*/macos | sort -V | tail -1)
export PATH="$T/venv/bin:$QT/bin:$PATH"

mkdir -p "$B"
rm -rf "$B/src/zshot.app" "$B"/src/*.dmg
cmake -G Ninja -S . -B "$B" -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_PREFIX_PATH="$QT" -DQt6_DIR="$QT/lib/cmake/Qt6" \
  -DCMAKE_OSX_ARCHITECTURES="$ARCH" -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 \
  -DCMAKE_OSX_SYSROOT="$(xcrun --sdk macosx --show-sdk-path)" > "$B.configure.log" ||
  { cat "$B.configure.log"; exit 1; }
nice -n 10 cmake --build "$B" -j "${ZSHOT_JOBS:-4}"

APP="$B/src/zshot.app"
cmake --build "$B" --target ui_language_test
# the runner is Apple Silicon without Rosetta: it cannot run x86_64 programs
if arch "-$ARCH" /usr/bin/true 2>/dev/null; then
  "$B/src/ui_language_test" "$APP/Contents/Resources/translations"
else
  echo "ui_language_test: built only, this Mac cannot run $ARCH"
fi
# macdeployqt copies the universal Qt frameworks: keep only this architecture
find "$APP/Contents" -type f \( -perm -u+x -o -name '*.dylib' \) -print0 |
  while IFS= read -r -d '' f; do
    if lipo -info "$f" 2>/dev/null | grep -q 'Architectures in the fat file'; then
      lipo -thin "$ARCH" "$f" -output "$f.thin" && mv "$f.thin" "$f"
    fi
  done
lipo -info "$APP/Contents/MacOS/zshot"
# thinning broke the ad hoc signatures of the build: sign ad hoc again
# (packaging/macos/sign_app.sh replaces it with Developer ID when the secrets exist)
codesign --force --deep --sign - "$APP"
