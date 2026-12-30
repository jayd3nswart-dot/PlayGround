#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project source.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the provided runtime scripts.}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p bash -n "$PROJECT_DIR/capture.sh"
# The runtime capture opens CAPTURE_URL verbatim, waits for the page and fonts,
# captures desktop and mobile, and closes the browser it launched in a finally block.
CAPTURE_STRICT="${CAPTURE_STRICT:-1}" /usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
