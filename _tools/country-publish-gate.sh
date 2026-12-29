#!/usr/bin/env bash
# Prepare and validate the exact country pages that may be published.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

case "${1:-}" in
  prepare)
    python -m py_compile _tools/generate_country_pages.py
    python _tools/generate_country_pages.py
    # Keep the existing manually researched guides untouched.
    git checkout HEAD -- almanya-vizesi/index.html
    git checkout HEAD -- portekiz-vizesi/index.html
    git checkout HEAD -- estonya-vizesi/index.html
    git checkout HEAD -- norvec-vizesi/index.html
    git checkout HEAD -- finlandiya-vizesi/index.html
    git checkout HEAD -- avusturya-vizesi/index.html
    git checkout HEAD -- belcika-vizesi/index.html
    git checkout HEAD -- danimarka-vizesi/index.html
    git checkout HEAD -- hollanda-vizesi/index.html
    git checkout HEAD -- isvec-vizesi/index.html
    git checkout HEAD -- cekya-vizesi/index.html
    git checkout HEAD -- ispanya-vizesi/index.html
    git checkout HEAD -- italya-vizesi/index.html
    git checkout HEAD -- fransa-vizesi/index.html
    git checkout HEAD -- polonya-vizesi/index.html
    git checkout HEAD -- isvicre-vizesi/index.html
    git checkout HEAD -- yunanistan-vizesi/index.html
    git checkout HEAD -- bulgaristan-vizesi/index.html
    git checkout HEAD -- hirvatistan-vizesi/index.html
    git checkout HEAD -- macaristan-vizesi/index.html
    git checkout HEAD -- romanya-vizesi/index.html
    git checkout HEAD -- slovakya-vizesi/index.html
    git checkout HEAD -- slovenya-vizesi/index.html
    git checkout HEAD -- malta-vizesi/index.html
    git checkout HEAD -- litvanya-vizesi/index.html
    git checkout HEAD -- letonya-vizesi/index.html
    ;;
  check)
    ;;
  *)
    echo "Usage: bash _tools/country-publish-gate.sh {prepare|check}" >&2
    exit 2
    ;;
esac

# All commands must succeed; a failure stops the workflow before it can push.
git diff --check
python _tools/site_audit.py
python _tools/check_sitemap.py
node --test _tools/worker-security.test.mjs
