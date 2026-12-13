#!/usr/bin/env bash
# Build a harness (tests/harness/<name>.cpp) from the zshot target's objects
# (minus main.cpp.obj), with the same compile flags and link libraries as
# zshot.exe.
# usage (MSYS2 UCRT64): tests/harness/make-harness.sh <build-dir> [name]
#   name: help-region (default) or config-vi
set -euo pipefail
export PATH=/ucrt64/bin:/usr/bin:$PATH
B=$1
N=${2:-help-region}
H=$(cd "$(dirname "$0")" && pwd)
cd "$B"
# flags of one of the target's sources, link line of zshot.exe
python - "$B" "$H" <<'EOF'
import re, sys, shlex
b, h = sys.argv[1], sys.argv[2]
nin = open(b + '/build.ninja', encoding='utf-8').read()
blocks = re.split(r'\n(?=build )', nin)
def vars_of(block):
    v = {}
    for line in block.splitlines()[1:]:
        m = re.match(r'\s+(\w+) = (.*)', line)
        if m: v[m.group(1)] = m.group(2)
    return v
comp = next(x for x in blocks if x.startswith('build src/CMakeFiles/flameshot.dir/core/flameshot.cpp.obj'))
cv = vars_of(comp)
link = next(x for x in blocks if re.match(r'build src[\\/]zshot\.exe', x) or x.startswith('build src/zshot.exe'))
first = link.splitlines()[0]
deps = first.split(':', 1)[1]
objs = [t for t in deps.replace('$\n', ' ').split() if t.endswith('.obj') and not t.endswith('main.cpp.obj')]
lv = vars_of(link)
with open(h + '/flags.txt', 'w') as f:
    f.write(cv.get('DEFINES', '') + ' ' + cv.get('INCLUDES', '') + ' ' + cv.get('FLAGS', ''))
with open(h + '/link.txt', 'w') as f:
    f.write(' '.join(objs) + ' ' + lv.get('LINK_FLAGS', '') + ' ' + lv.get('LINK_LIBRARIES', ''))
print(len(objs), 'objects')
EOF
# the harness needs the target's moc'd headers: compile it like a target source
eval "c++ $(cat "$H/flags.txt") -c \"$H/$N.cpp\" -o \"$H/$N.obj\""
mkdir -p "$H/bin"
eval "c++ -O1 \"$H/$N.obj\" $(cat "$H/link.txt") -mconsole -o \"$H/bin/$N.exe\""
echo built "$H/bin/$N.exe"
