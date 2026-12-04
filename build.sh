#!/usr/bin/env bash
# Build dist/kwin-wine-autoraise-<version>.kwinscript, which can be installed from
# System Settings → Window Management → KWin Scripts → Install from File.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["KPlugin"]["Version"])' "$HERE/package/metadata.json")"
OUT="$HERE/dist/kwin-wine-autoraise-$VERSION.kwinscript"

mkdir -p "$HERE/dist"
rm -f "$OUT"
# A .kwinscript is a zip file with metadata.json and contents/ at the top level.
python3 - "$HERE/package" "$OUT" <<'EOF'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(src):
        for f in sorted(files):
            p = os.path.join(root, f)
            z.write(p, os.path.relpath(p, src))
EOF
echo "$OUT"
