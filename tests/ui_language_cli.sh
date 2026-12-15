#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Language of a real zshot binary (text of `zshot --help`) for the language
# settings of a Linux desktop. Run by CI on the build and on the AppImage.
# usage: tests/ui_language_cli.sh <zshot-executable>   (in the source folder)
set -euo pipefail
ZSHOT=$1
export HOME XDG_CONFIG_HOME
HOME=$(mktemp -d)
XDG_CONFIG_HOME=$HOME/.config
trap 'rm -rf "$HOME"' EXIT
fail=0

CONFIG=$XDG_CONFIG_HOME/zshot/zshot.ini
mkdir -p "$(dirname "$CONFIG")"

help_text() { # <LANG> [LANGUAGE]
  env -u LC_ALL -u LC_MESSAGES LANG="$1" LANGUAGE="${2:-}" \
    QT_QPA_PLATFORM=offscreen "$ZSHOT" --help 2>/dev/null || true
}

# reference: the help text with each language chosen in the settings
declare -A REF
for l in en vi es pt_BR zh_CN zh_TW zh_HK fil hi id de_DE fr; do
  printf '[General]\nuiLanguage=%s\n' "$l" > "$CONFIG"
  REF[$l]=$(help_text C.UTF-8)
  for other in "${!REF[@]}"; do
    if [ -z "${REF[$l]}" ] ||
      { [ "$other" != "$l" ] && [ "${REF[$other]}" = "${REF[$l]}" ]; }; then
      echo "FAIL help text of $l is empty or the same as $other"
      fail=1
    fi
  done
done
rm -f "$CONFIG"

check() { # <expected language> <LANG> [LANGUAGE]
  local help
  help=$(help_text "$2" "${3:-}")
  if [ "$help" = "${REF[$1]}" ]; then
    echo "ok   LANG=$2 LANGUAGE=${3:-} -> $1"
  else
    echo "FAIL LANG=$2 LANGUAGE=${3:-}: expected $1, got: $(head -3 <<< "$help")"
    fail=1
  fi
}

echo "no language chosen: follows the system"
check es es_MX.UTF-8
check es es_ES.UTF-8
check pt_BR pt_BR.UTF-8
check zh_CN zh_CN.UTF-8
check zh_TW zh_TW.UTF-8
check zh_HK zh_HK.UTF-8
check fil fil_PH.UTF-8
check fil tl_PH.UTF-8
check hi hi_IN.UTF-8
check id id_ID.UTF-8
check de_DE de_AT.UTF-8
check fr fr_CA.UTF-8
check vi vi_VN.UTF-8
check en en_US.UTF-8
check en is_IS.UTF-8
check en C.UTF-8
check fr is_IS.UTF-8 is:fr_CA:de
check en vi_VN.UTF-8 en_US:vi

echo "language chosen in the settings: kept, whatever the system"
printf '[General]\nuiLanguage=vi\n' > "$CONFIG"
check vi de_DE.UTF-8
check vi en_US.UTF-8
printf '[General]\nuiLanguage=auto\n' > "$CONFIG"
check de_DE de_DE.UTF-8
exit $fail
