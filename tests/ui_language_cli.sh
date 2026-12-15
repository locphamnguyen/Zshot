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

# description of the program in the .ts of a language; "en" is the source
description() {
  python3 - "$1" <<'EOF'
import sys
import xml.etree.ElementTree as ET
SOURCE = "Powerful yet simple to use screenshot software."
if sys.argv[1] == "en":
    print(SOURCE)
    sys.exit()
ts = f"data/translations/Internationalization_{sys.argv[1]}.ts"
for message in ET.parse(ts).getroot().iter("message"):
    if (message.findtext("source") == SOURCE
            and message.find("translation").get("type") is None):
        print(message.findtext("translation"))
        break
EOF
}

check() { # <expected language> <LANG> [LANGUAGE]
  local help
  help=$(env -u LC_ALL -u LC_MESSAGES LANG="$2" LANGUAGE="${3:-}" \
    QT_QPA_PLATFORM=offscreen "$ZSHOT" --help 2>/dev/null) || true
  if grep -qF -- "$(description "$1")" <<< "$help"; then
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
mkdir -p "$XDG_CONFIG_HOME/zshot"
printf '[General]\nuiLanguage=vi\n' > "$XDG_CONFIG_HOME/zshot/zshot.ini"
check vi de_DE.UTF-8
check vi en_US.UTF-8
printf '[General]\nuiLanguage=auto\n' > "$XDG_CONFIG_HOME/zshot/zshot.ini"
check de_DE de_DE.UTF-8
exit $fail
