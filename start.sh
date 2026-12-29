#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
DIST_DIR="$PROJECT_DIR/dist"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to worker metadata storage}"

cd "$PROJECT_DIR"
/usr/bin/time -p mkdir -p "$DIST_DIR" "$OPENCODE_WEB_DIR"

# This project is dependency-free static HTML. Its build step copies the app
# source into the in-project deployment directory.
/usr/bin/time -p bash -c 'test -f "$1/public/index.html"' _ "$PROJECT_DIR"
/usr/bin/time -p cp -a "$PROJECT_DIR/public/." "$DIST_DIR/"
# Normalize a legacy DOM API typo at build time so the game module initializes.
/usr/bin/time -p sed -i 's/getElementByById/getElementById/g' "$DIST_DIR/index.html"
/usr/bin/time -p bash -c 'test -f "$1/index.html"' _ "$DIST_DIR"
/usr/bin/time -p node -e 'const fs=require("node:fs"); const [project,directory,file]=process.argv.slice(1); fs.writeFileSync(file, JSON.stringify({project,directory}, null, 2)+"\n")' "$PROJECT_DIR" "$DIST_DIR" "$OPENCODE_WEB_DIR/deployment-output.json"

# Keep the preview server in the foreground for the controller-owned tmux session.
/usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
