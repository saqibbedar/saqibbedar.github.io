#!/usr/bin/env bash
# Assemble the publish directory and the GitHub Pages artifact tarball.
#
# Single source of truth for WHAT gets deployed. Used by:
#   - .github/workflows/deploy.yml  (real deploy)
#   - .github/workflows/ci.yml      (deploy dry-run on PRs)
#   - `just build`                  (local check)
#
# Usage: scripts/build_site.sh [OUT_DIR] [TAR_PATH]
#   OUT_DIR  defaults to _site
#   TAR_PATH defaults to $RUNNER_TEMP/artifact.tar, or OUT_DIR/../artifact.tar locally
set -euo pipefail

OUT_DIR="${1:-_site}"
TAR_PATH="${2:-${RUNNER_TEMP:-$(dirname "$OUT_DIR")}/artifact.tar}"

# Publish allow-list: only these paths are served. Add new top-level paths here.
FILES=(index.html sitemap.xml robots.txt google90204ddbeb9f3cf5.html)
DIRS=(assets css js projects resume .well-known)
# Files that must exist in the artifact or the deploy is considered broken.
MUST_SHIP=(./index.html ./.well-known/discord ./google90204ddbeb9f3cf5.html)

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
cp "${FILES[@]}" "$OUT_DIR"/
cp -r "${DIRS[@]}" "$OUT_DIR"/

# Same flags as actions/upload-pages-artifact, minus its --exclude=".[^/]*"
# (which would silently drop .well-known/ in v4).
tar --dereference --hard-dereference \
    --directory "$OUT_DIR" \
    -cf "$TAR_PATH" \
    --exclude=.git --exclude=.github \
    .

listing="$(tar -tf "$TAR_PATH")"
missing=0
for f in "${MUST_SHIP[@]}"; do
  if ! grep -qxF "$f" <<<"$listing"; then
    echo "::error::$f is missing from the Pages artifact"
    missing=1
  fi
done
[ "$missing" -eq 0 ] || exit 1

echo "✓ Built $OUT_DIR and $TAR_PATH ($(wc -l <<<"$listing") entries; required files present)"
