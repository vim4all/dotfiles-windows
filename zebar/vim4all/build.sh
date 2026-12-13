#!/usr/bin/env bash
# Build bar.js from src/bar.jsx: React (production), Zebar's library and the bar
# in one minified file. Needs Node; runs in WSL or Git Bash. Restart Zebar after.
# Versions are pinned so a rebuild gives the same bar.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cd "$work"
npm init -y >/dev/null
npm install --silent --no-audit --no-fund \
  react@18.3.1 react-dom@18.3.1 zebar@3.3.1 esbuild@0.28.2

NODE_PATH="$work/node_modules" ./node_modules/.bin/esbuild "$here/src/bar.jsx" \
  --bundle --minify --format=esm --target=es2022 \
  --define:process.env.NODE_ENV='"production"' \
  --legal-comments=none \
  --outfile="$here/bar.js"
