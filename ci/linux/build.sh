#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Linux job of Zshot CI, run inside the ci/linux/Dockerfile image:
#   clang-format check, build, .deb (Ubuntu 24.04+ / Debian 13) and AppImage.
# usage: ci/linux/build.sh <build-dir> <out-dir>   (in the source folder)
set -euo pipefail

SRC=$(pwd)
B=$1
OUT=$2
VERSION=$(sed -n 's/^set(FLAMESHOT_VERSION \([0-9.]*\))/\1/p' CMakeLists.txt)
ARCH=$(dpkg --print-architecture)
mkdir -p "$B" "$OUT"

echo "::group::clang-format 11"
find src \( -name '*.h' -o -name '*.cpp' \) -print0 |
  xargs -0 clang-format --style=file --dry-run --Werror
echo "::endgroup::"

echo "::group::translations complete"
# languages that must stay fully translated (ci/complete_translations.txt)
TR_FAIL=0
for lang in $(cat ci/complete_translations.txt); do
  echo "$lang:"
  bash ci/check_translations.sh "$lang" || TR_FAIL=1
done
[ "$TR_FAIL" = 0 ]
echo "::endgroup::"

echo "::group::build"
cmake -S "$SRC" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr -DUSE_LAUNCHER_ABSOLUTE_PATH=OFF \
  -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache
cmake --build "$B" -j "${ZSHOT_JOBS:-2}"
ccache -s | grep -iE 'hits|size' || true
echo "::endgroup::"

ROOT="$B/root"
rm -rf "$ROOT"
DESTDIR="$ROOT" cmake --install "$B" > /dev/null
# static helper libraries (KDSingleApplication...) and their headers
rm -rf "$ROOT/usr/include" "$ROOT/usr/lib"
# every Exec= of the desktop and D-Bus files must name an installed binary
grep -h '^Exec=' "$ROOT"/usr/share/applications/*.desktop "$ROOT"/usr/share/dbus-1/services/*.service |
  awk '{sub(/^Exec=/, ""); print $1}' | sort -u | while read -r exe; do
    [ -x "$ROOT/usr/bin/${exe##*/}" ] || { echo "Exec names a missing binary: $exe"; exit 1; }
  done

echo "::group::UI language"
cmake --build "$B" --target ui_language_test
"$B/src/ui_language_test" "$B/src/translations"
bash tests/ui_language_cli.sh "$B/src/zshot"
echo "::endgroup::"

echo "::group::tests/cli_capture.sh"
HOME=$(mktemp -d) bash tests/cli_capture.sh "$B/src/zshot" "$B/cli-test"
echo "::endgroup::"

echo "::group::deb"
DEB="$B/deb"
rm -rf "$DEB"
cp -a "$ROOT" "$DEB"
mkdir -p "$DEB/DEBIAN" "$B/shlibs/debian"
# dpkg-shlibdeps wants a debian/control next to it
printf 'Source: zshot\n\nPackage: zshot\nArchitecture: any\n' > "$B/shlibs/debian/control"
DEPENDS=$(cd "$B/shlibs" && dpkg-shlibdeps -O "$DEB/usr/bin/"* 2>/dev/null |
  sed -n 's/^shlibs:Depends=//p')
cat > "$DEB/DEBIAN/control" <<EOF
Package: zshot
Version: $VERSION-1
Section: graphics
Priority: optional
Architecture: $ARCH
Depends: $DEPENDS, qt6-qpa-plugins, hicolor-icon-theme
Recommends: xdg-desktop-portal-gtk | xdg-desktop-portal-gnome | xdg-desktop-portal-kde | xdg-desktop-portal-wlr, grim
Suggests: qt6-image-formats-plugins
Conflicts: flameshot
Installed-Size: $(du -sk "$DEB/usr" | cut -f1)
Maintainer: Nguyen Tien Loc <locnt@locnguyendata.com>
Homepage: https://github.com/locphamnguyen/Zshot
Description: Screenshots with annotations and beautiful backgrounds
 Zshot is a screen capture and annotation tool based on Flameshot
 (GPLv3). Source code: https://github.com/locphamnguyen/Zshot
EOF
fakeroot dpkg-deb --build -Zxz "$DEB" "$OUT/zshot_${VERSION}-1_${ARCH}.deb"
dpkg-deb --info "$OUT/zshot_${VERSION}-1_${ARCH}.deb" | sed -n '/Package/,/Conflicts/p'
echo "::endgroup::"

echo "::group::AppImage"
APPDIR="$B/AppDir"
rm -rf "$APPDIR"
cp -a "$ROOT" "$APPDIR"
(
  cd "$B"
  export QMAKE=/usr/lib/qt6/bin/qmake
  export EXTRA_PLATFORM_PLUGINS="libqwayland-generic.so"
  export EXTRA_QT_MODULES="waylandcompositor"
  export LDAI_OUTPUT="$OUT/Zshot-${VERSION}-x86_64.AppImage"
  linuxdeploy-x86_64.AppImage --appdir "$APPDIR" --plugin qt --output appimage > "$B/appimage.log" 2>&1 ||
    { tail -40 "$B/appimage.log"; exit 1; }
)
QT_QPA_PLATFORM=offscreen "$OUT/Zshot-${VERSION}-x86_64.AppImage" --version
# the AppImage finds its own translations, not those of an installed Zshot
bash tests/ui_language_cli.sh "$OUT/Zshot-${VERSION}-x86_64.AppImage"
echo "::endgroup::"

cd "$OUT"
sha256sum ./*.deb ./*.AppImage | tee SHA256SUMS
