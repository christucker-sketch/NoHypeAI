#!/usr/bin/env bash
set -euo pipefail

# Packages NoHypeAI paid product files for upload to Cloudflare R2.
# Usage:
#   CONTENT_DIR=/path/to/content/outputs ./scripts/package-downloads.sh
# Defaults to the latest reviewed local Content4 output if present.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTENT_DIR="${CONTENT_DIR:-/home/ct_admin/.openclaw/workspace/tmp/nohypeai-content4-review/outputs}"
OUT_DIR="$ROOT/private-downloads"
DEEP_DIVES_DIR="$CONTENT_DIR/deep-dives"

STARTER_SRC="$CONTENT_DIR/no-bullshit-ai-starter-pack.pdf"
STARTER_OUT="$OUT_DIR/nohypeai-starter-pack-2026-v1.pdf"
DEEP_OUT="$OUT_DIR/nohypeai-deep-dive-library-2026-v1.zip"
COMPLETE_OUT="$OUT_DIR/nohypeai-complete-bundle-2026-v1.zip"

if [ ! -f "$STARTER_SRC" ]; then
  echo "Missing starter PDF: $STARTER_SRC" >&2
  exit 1
fi
if [ ! -d "$DEEP_DIVES_DIR" ]; then
  echo "Missing deep-dives directory: $DEEP_DIVES_DIR" >&2
  exit 1
fi

mkdir -p "$OUT_DIR" "$OUT_DIR/stage/deep-dives" "$OUT_DIR/stage/complete-bundle/deep-dives"
rm -rf "$OUT_DIR/stage"
mkdir -p "$OUT_DIR/stage/deep-dives" "$OUT_DIR/stage/complete-bundle/deep-dives"

cp "$STARTER_SRC" "$STARTER_OUT"
cp "$STARTER_SRC" "$OUT_DIR/stage/complete-bundle/NoHypeAI-Starter-Pack-2026-v1.pdf"

for pdf in "$DEEP_DIVES_DIR"/*.pdf; do
  base="$(basename "$pdf")"
  cp "$pdf" "$OUT_DIR/stage/deep-dives/$base"
  cp "$pdf" "$OUT_DIR/stage/complete-bundle/deep-dives/$base"
done

python3 - <<PY
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

def zip_dir(src, dest):
    src = Path(src)
    dest = Path(dest)
    if dest.exists():
        dest.unlink()
    with ZipFile(dest, 'w', ZIP_DEFLATED) as z:
        for p in sorted(src.rglob('*')):
            if p.is_file():
                z.write(p, p.relative_to(src))

zip_dir('$OUT_DIR/stage/deep-dives', '$DEEP_OUT')
zip_dir('$OUT_DIR/stage/complete-bundle', '$COMPLETE_OUT')
PY

rm -rf "$OUT_DIR/stage"

cat <<EOF
Packaged downloads:
- $STARTER_OUT
- $DEEP_OUT
- $COMPLETE_OUT

R2 object keys:
- products/nohypeai-starter-pack-2026-v1.pdf
- products/nohypeai-deep-dive-library-2026-v1.zip
- products/nohypeai-complete-bundle-2026-v1.zip
EOF
