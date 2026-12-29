#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"

cd "$PROJECT_DIR"
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
# default-capture opens the exact CAPTURE_URL in isolated browser pages, waits
# for rendered content, saves desktop/mobile PNGs, and closes its browser.
set +e
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e
exit "$status"
