#!/usr/bin/env bash
set -euo pipefail

# Upload packaged NoHypeAI paid product files to Cloudflare R2.
# Requires Wrangler authentication via `wrangler login` or CLOUDFLARE_API_TOKEN.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT/private-downloads"
BUCKET="${NOHYPEAI_R2_BUCKET:-nohypeai-downloads}"

files=(
  "nohypeai-starter-pack-2026-v1.pdf:products/nohypeai-starter-pack-2026-v1.pdf:application/pdf"
  "nohypeai-deep-dive-library-2026-v1.zip:products/nohypeai-deep-dive-library-2026-v1.zip:application/zip"
  "nohypeai-complete-bundle-2026-v1.zip:products/nohypeai-complete-bundle-2026-v1.zip:application/zip"
)

for item in "${files[@]}"; do
  IFS=: read -r local_name key content_type <<<"$item"
  local_path="$OUT_DIR/$local_name"
  if [ ! -f "$local_path" ]; then
    echo "Missing packaged file: $local_path" >&2
    echo "Run ./scripts/package-downloads.sh first." >&2
    exit 1
  fi
  npx wrangler r2 object put "$BUCKET/$key" --file "$local_path" --content-type "$content_type" --remote
done

echo "Uploaded NoHypeAI product downloads to R2 bucket: $BUCKET"
