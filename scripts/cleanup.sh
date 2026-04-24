#!/usr/bin/env bash
# =============================================================================
# scripts/cleanup.sh
#
# Remove temp files older than 7 days from /tmp.
# Safe to run on macOS and Linux.
# =============================================================================

set -euo pipefail

MAX_AGE_DAYS="${CLEANUP_MAX_AGE_DAYS:-7}"
TARGET_DIR="${CLEANUP_TARGET_DIR:-/tmp}"

echo "[$(date -u)] Cleaning files older than $MAX_AGE_DAYS days in $TARGET_DIR"

if [[ "$(uname)" == "Darwin" ]]; then
  # macOS: -mtime takes minutes, use -atime +Nd syntax differently
  find "$TARGET_DIR" -maxdepth 1 -type f -mtime +"$MAX_AGE_DAYS" -delete
else
  find "$TARGET_DIR" -maxdepth 1 -type f -mtime +"$MAX_AGE_DAYS" -delete
fi

echo "[$(date -u)] Cleanup complete"
