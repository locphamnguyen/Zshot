#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Fails when a UI string of src/ has no finished translation in
# data/translations/Internationalization_<lang>.ts (issue #15): runs lupdate
# on a copy of the .ts and counts the messages left "unfinished" (strings
# that are new in the code, or changed since the last translation).
# usage: ci/check_translations.sh <lang>   (in the source folder)
set -euo pipefail
LANG_CODE=$1
TS=data/translations/Internationalization_${LANG_CODE}.ts
LUPDATE=${LUPDATE:-$(command -v lupdate || echo /usr/lib/qt6/bin/lupdate)}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cp "$TS" "$TMP/check.ts"
"$LUPDATE" -silent src -ts "$TMP/check.ts"
python3 - "$TMP/check.ts" <<'EOF'
import sys
import xml.etree.ElementTree as ET
missing = []
for ctx in ET.parse(sys.argv[1]).getroot().iter("context"):
    for msg in ctx.iter("message"):
        if msg.find("translation").get("type") == "unfinished":
            missing.append((ctx.findtext("name"), msg.findtext("source")))
for name, src in missing:
    print(f"untranslated: [{name}] {src!r}")
print(f"{len(missing)} untranslated string(s)")
sys.exit(1 if missing else 0)
EOF
